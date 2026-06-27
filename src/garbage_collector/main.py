import boto3

def lambda_handler(event, context):
    ec2 = boto3.client('ec2')
    
    # 1. Sweep for unattached Elastic Block Store (EBS) volumes [3]
    volumes = ec2.describe_volumes(Filters=[{'Name': 'status', 'Values': ['available']}])
    for vol in volumes['Volumes']:
        print(f"Deleting unattached volume: {vol['VolumeId']}")
        ec2.delete_volume(VolumeId=vol['VolumeId'])
        
    # 2. Sweep for unassociated Elastic IPs (EIPs) [3]
    addresses = ec2.describe_addresses()
    for addr in addresses['Addresses']:
        if 'InstanceId' not in addr and 'NetworkInterfaceId' not in addr:
            print(f"Releasing unassociated EIP: {addr['PublicIp']}")
            ec2.release_address(AllocationId=addr['AllocationId'])

    return {"status": "Cleanup complete"}
