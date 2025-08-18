provider "aws" {
  region = "us-east-1"
}


# Lambda function
resource "aws_lambda_function" "lambda_organizer" {
  function_name    = "lambda_organizer"
  handler          = "lambda_function.lambda_handler"
  role             = aws_iam_role.lambda_organizer_role.arn
  runtime = "python3.9"
  filename = "../lambda_function.zip"
  source_code_hash = filebase64sha256("../lambda_function.zip")
  environment {
    variables = {
      SQS_URL = "https://sqs.us-east-1.amazonaws.com/787860407830/sqs-lambda-organizer.fifo"
    }
    
  }

}

resource "aws_apigatewayv2_api" "api-gtw" {
  name                       = "invoke-lambdas"
  protocol_type              = "HTTP"
}

# Criando integracao entre lambda e api-gtw
resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id           = aws_apigatewayv2_api.api-gtw.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.lambda_organizer.invoke_arn
  payload_format_version = "2.0"
}

#criando rotas
resource "aws_apigatewayv2_route" "route_get" {
  api_id    = aws_apigatewayv2_api.api-gtw.id
  route_key = "GET /invoke"

  target = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}


# Lambda permitindo ser invokada pelo api-gtw
resource "aws_lambda_permission" "api_gateway_permission" {
  statement_id  = "AllowAPIGatewayInvoke"  # nome único e descritivo da permissão
  action        = "lambda:InvokeFunction"  # ação permitida
  function_name = aws_lambda_function.lambda_organizer.function_name
  principal     = "apigateway.amazonaws.com"  # quem está autorizado (API Gateway)
  source_arn    = "${aws_apigatewayv2_api.api-gtw.execution_arn}/*/*"  # de onde pode invocar
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.api-gtw.id
  name        = "$default"
  auto_deploy = true
}

# Ajustando o tempo de retencao dos logs no cloudwatch para essa lambda
resource "aws_cloudwatch_log_group" "lambda_log_group" {
  name              = "/aws/lambda/lambda_organizer"
  retention_in_days = 1  # opcoes: 1, 3, 7, 30, 90, etx
}


# criando a fila sqs
resource "aws_sqs_queue" "sqs" {
  name                        = "sqs-lambda-organizer.fifo"
  fifo_queue                  = true
  content_based_deduplication = true
}

resource "aws_lambda_event_source_mapping" "sqs_event" {
  event_source_arn = aws_sqs_queue.sqs.arn
  function_name    = aws_lambda_function.lambda_organizer.arn
  batch_size       = 10
  enabled          = true
}