from aws_lambda_powertools.event_handler.api_gateway import Router
from aws_lambda_powertools.logging import Logger
from integrations.integrations import Integration
from app.lambda_function import app


router = Router()
logger = Logger()


@router.post('/invoke')
def invoke_lambda_cep():
  body = app.current_event.json_body 
  logger.info(f"API Gateway - evento recebido: {body}")
  integration = Integration()
  integration.send_message("Enviando payload pelo SQS")

def sqs_handler(event): 
  logger.info(f"SQS - evento recebido: {event}")

