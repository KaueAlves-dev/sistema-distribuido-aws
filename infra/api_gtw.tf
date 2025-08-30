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
  route_key = "POST /invoke"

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