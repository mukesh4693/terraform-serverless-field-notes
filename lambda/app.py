
import json
import os
import uuid
from datetime import datetime, timezone

import boto3
from botocore.exceptions import ClientError


# Read DynamoDB table name from Lambda environment variable
TABLE_NAME = os.environ["TABLE_NAME"]

# Connect to DynamoDB
dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(TABLE_NAME)


def response(status_code, body):
    """Return an HTTP response to API Gateway."""

    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json"
        },
        "body": json.dumps(body)
    }


def lambda_handler(event, context):
    """Main Lambda entry point."""

    try:
        # Identify HTTP method and requested path
        method = event.get("requestContext", {}).get(
            "http", {}
        ).get("method")

        path = event.get("rawPath", "/")

        # CREATE NOTE
        if method == "POST" and path == "/notes":

            body = event.get("body") or "{}"
            data = json.loads(body)

            title = data.get("title", "").strip()
            content = data.get("content", "").strip()

            if not title or not content:
                return response(400, {
                    "message": "Title and content are required"
                })

            note = {
                "note_id": str(uuid.uuid4()),
                "title": title,
                "content": content,
                "created_at": datetime.now(
                    timezone.utc
                ).isoformat()
            }

            table.put_item(Item=note)

            return response(201, {
                "message": "Note created successfully",
                "note": note
            })

        # LIST ALL NOTES
        elif method == "GET" and path == "/notes":

            result = table.scan()

            return response(200, {
                "notes": result.get("Items", [])
            })

        # GET ONE NOTE
        elif method == "GET" and path.startswith("/notes/"):

            note_id = path.split("/")[-1]

            if not note_id:
                return response(400, {
                    "message": "Note ID is required"
                })

            result = table.get_item(
                Key={"note_id": note_id}
            )

            note = result.get("Item")

            if not note:
                return response(404, {
                    "message": "Note not found"
                })

            return response(200, {
                "note": note
            })

        # INVALID ROUTE
        return response(404, {
            "message": "Route not found"
        })

    except json.JSONDecodeError:
        return response(400, {
            "message": "Invalid JSON request body"
        })

    except ClientError as error:
        print("AWS service error:", str(error))

        return response(500, {
            "message": "Database operation failed"
        })

    except Exception as error:
        print("Unexpected error:", str(error))

        return response(500, {
            "message": "Internal server error"
        })
