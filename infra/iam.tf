# Data - essa é a criação dos dados da minha policy, aqui eu permito que uma lambda assuma uma role
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}




resource "aws_iam_role" "lambda_organizer_role" {
  name               = "lambda_organizer_role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Atrela uma policy na minha role criada anteriormente
resource "aws_iam_role_policy_attachment" "attach_basic_execution" {
  role       = aws_iam_role.lambda_organizer_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}


# SQS
data "aws_iam_policy_document" "sqs_data_policy"{
  statement {
    effect = "Allow"
    actions = [
      "sqs:SendMessage",
      "sqs:ReceiveMessage", 
      "sqs:DeleteMessage", 
      "sqs:GetQueueAttributes"
      ]

    resources = [aws_sqs_queue.sqs.arn] 

  }

}

# Cria a policy gerenciada a partir do documento acima
resource "aws_iam_policy" "sqs_policy" {
  name   = "lambda_sqs_policy"
  policy = data.aws_iam_policy_document.sqs_data_policy.json
}

resource "aws_iam_role_policy_attachment" "attach_sqs_policy" {
  role       = aws_iam_role.lambda_organizer_role.name
  policy_arn = aws_iam_policy.sqs_policy.arn
}

