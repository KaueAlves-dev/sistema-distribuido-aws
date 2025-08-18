import boto3
import os
import json
from aws_lambda_powertools.logging import Logger


logger = Logger()
class Integration():

  def __init__(self):
    self.client = boto3.client('sqs', region_name='us-east-1')


  def invoke_lambda(self, lambda_name, payload):
    response = self.client.invoke(FunctionName=lambda_name,
                                  InvocationType="RequestResponse",
                                  Payload=payload
                                  )
    
    if isinstance(response, dict):
      logger.info('Response é um dicionário')
      if response['status_code'] == 200:
        return json.loads(response['body'])
      
      raise ValueError('erro ao invocar a lambda')

    logger.info('Response é um json')
    response_dict = json.loads(response)

    if response['status_code'] == 200:
        return json.loads(response_dict['body'])
      
    raise ValueError('erro ao invocar a lambda')               