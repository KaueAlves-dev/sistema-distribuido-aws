import boto3
import os
import json
from aws_lambda_powertools.logging import Logger

logger = Logger()
class Integration():

  def __init__(self):
    self.client = boto3.client('sqs', region_name='us-east-1')


  def send_message(self, payload):
    response = self.client.send_message(
      QueueUrl=os.environ["SQS_URL"], 
      MessageBody=payload)
    logger.info(response)
                  