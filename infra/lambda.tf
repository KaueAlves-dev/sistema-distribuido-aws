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

