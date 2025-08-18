from routes.index import router
from aws_lambda_powertools.event_handler import APIGatewayHttpResolver
from aws_lambda_powertools.logging import Logger
from aws_lambda_powertools.utilities.typing import LambdaContext

context = LambdaContext()
app = APIGatewayHttpResolver()
app.include_router(router)
logger = Logger()
mock_event = {
    "version": "2.0",
    "routeKey": "GET /test",
    "rawPath": "/test",
    "rawQueryString": "",
    "headers": {"accept": "*/*", "host": "localhost"},
    "requestContext": {
        "stage": "$default",
        "http": {
            "method": "GET",
            "path": "/test"
        }
    },
    "isBase64Encoded": False
}

def lambda_handler(event: dict, context: LambdaContext):
  logger.info("oi")
  return app.resolve(event, context)



lambda_handler(mock_event, context)