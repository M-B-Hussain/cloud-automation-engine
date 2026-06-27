import boto3
import json
import os
import urllib3
from datetime import datetime, timedelta

def lambda_handler(event, context):
    ce = boto3.client('cost-explorer')
    http = urllib3.PoolManager()
    
    # 1. Define Time Window (Yesterday)
    end = datetime.now().date()
    start = end - timedelta(days=1)
    
    # 2. Query AWS Cost Explorer
    response = ce.get_cost_and_usage(
        TimePeriod={'Start': str(start), 'End': str(end)},
        Granularity='DAILY',
        Metrics=['UnblendedCost']
    )
    
    amount = response['ResultsByTime']['Total']['UnblendedCost']['Amount']
    currency = response['ResultsByTime']['Total']['UnblendedCost']['Unit']
    
    # 3. Format Slack Message
    slack_message = {
        "text": f"🚀 *Daily Cost Report*: Your AWS spend for {start} was *{float(amount):.2f} {currency}*."
    }
    
    # 4. Send to Slack Webhook
    webhook_url = os.environ['SLACK_WEBHOOK_URL']
    http.request('POST', webhook_url, body=json.dumps(slack_message))

    return {"status": "Alert sent"}
