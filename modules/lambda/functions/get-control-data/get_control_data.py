"""
get-control-data
Returns control/configuration data for IVR flows.

PLACEHOLDER — replace with production code before deploying to UAT/Prod.
This stub allows terraform plan/apply to succeed on initial infrastructure
bootstrap. Returns a safe default response to Connect.
"""
import json
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, context):
    logger.info("Event: %s", json.dumps(event))

    # Stub response — safe default for Connect flow invocation
    return {
        "statusCode": 200,
        "body": {
            "function": "get-control-data",
            "status": "placeholder",
            "message": "Replace this stub with production code before go-live."
        }
    }
