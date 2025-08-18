from routes.index import router, sqs_handler
from aws_lambda_powertools.event_handler import APIGatewayHttpResolver
from aws_lambda_powertools.logging import Logger
from aws_lambda_powertools.utilities.typing import LambdaContext


context = LambdaContext()
app = APIGatewayHttpResolver()
app.include_router(router)
logger = Logger()

def lambda_handler(event: dict, context: LambdaContext):
  logger.info("oi")
  if 'Records' in event:
    sqs_handler(event)
  return app.resolve(event, context)
