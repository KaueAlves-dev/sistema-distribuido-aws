# criando a fila sqs
resource "aws_sqs_queue" "sqs" {
  name                        = "sqs-lambda-organizer.fifo"
  fifo_queue                  = true
  content_based_deduplication = true
}


resource "aws_lambda_event_source_mapping" "sqs_event" {
  event_source_arn = aws_sqs_queue.sqs.arn
  function_name    = "arn:aws:lambda:us-east-1:787860407830:function:lambda_consumer_ia"
  batch_size       = 10
  enabled          = true
}

