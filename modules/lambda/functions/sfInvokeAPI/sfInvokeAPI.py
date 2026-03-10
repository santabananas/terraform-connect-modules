"""
sfInvokeAPI
Salesforce API bridge for Amazon Connect.

PLACEHOLDER — In UAT/Prod this is deployed via the AWS Serverless Application
Repository (amazon-connect-salesforce-lambda). This stub allows sandbox/staging
deployments to succeed without Salesforce credentials or SAR access.

Returns a safe default response to Connect flows.
"""
import json
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, context):
    logger.info("Event: %s", json.dumps(event))

    return {
        "statusCode": 200,
        "body": {
            "function": "sfInvokeAPI",
            "status": "placeholder",
            "message": "Replace with SAR deployment before go-live."
        }
    }
