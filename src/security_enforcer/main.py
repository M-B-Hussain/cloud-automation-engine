import boto3
import json
import os
import urllib3

def lambda_handler(event, context):
    ec2 = boto3.client('ec2')
    http = urllib3.PoolManager()
    
    # 1. Parse details from the EventBridge / CloudTrail event
    detail = event.get('detail', {})
    group_id = detail.get('requestParameters', {}).get('groupId')
    ip_permissions = detail.get('requestParameters', {}).get('ipPermissions', {}).get('items', [])
    
    for permission in ip_permissions:
        port = permission.get('toPort')
        ip_ranges = permission.get('ipRanges', {}).get('items', [])
        
        for ip_range in ip_ranges:
            cidr = ip_range.get('cidrIp')
            
            # 2. Check for unauthorized wide-open access (0.0.0.0/0) on sensitive ports
            if cidr == "0.0.0.0/0" and port in [3, 4]:
                print(f"CRITICAL: Unauthorized rule detected on SG {group_id} for port {port}. Revoking...")
                
                # 3. Instant Remediation: Revoke the rule
                ec2.revoke_security_group_ingress(
                    GroupId=group_id,
                    IpPermissions=[permission]
                )
                
                # 4. Notify Slack
                slack_message = {
                    "text": f"🚨 *Security Drift Remediation*: Revoked wide-open access to port *{port}* on Security Group *{group_id}*."
                }
                webhook_url = os.environ['SLACK_WEBHOOK_URL']
                http.request('POST', webhook_url, body=json.dumps(slack_message))

    return {"status": "Drift check complete"}
