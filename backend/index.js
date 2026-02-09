const express = require('express');
const AWS = require('aws-sdk');
const axios = require('axios');

const app = express();
const ecs = new AWS.ECS({ region: 'your-region' });
const ec2 = new AWS.EC2({ region: 'your-region' });

const clusterName = 'your-cluster-name';
const taskDefinition = 'your-task-definition';
const subnetId = 'your-subnet-id'; // Specify the subnet for your ECS tasks

// Function to check if Node.js app is running
const checkNodeAppHealth = async (publicIp) => {
    try {
        const response = await axios.get(`http://${publicIp}:8080/health`);
        return response.status === 200;
    } catch (error) {
        console.log('Node.js app is not ready yet:', error.message);
        return false;
    }
};

// Function to get public IP from ENI ID
const getPublicIpFromEniId = async (eniId) => {
    const { NetworkInterfaces } = await ec2.describeNetworkInterfaces({ NetworkInterfaceIds: [eniId] }).promise();
    return NetworkInterfaces[0]?.Association?.PublicIp;
};

app.post('/create-room', async (req, res) => {
    try {
        // Step 1: Run the ECS task
        const { tasks: [task] } = await ecs.runTask({
            cluster: clusterName,
            taskDefinition,
            launchType: 'FARGATE',
            networkConfiguration: {
                awsvpcConfiguration: {
                    subnets: [subnetId],
                    assignPublicIp: 'ENABLED',
                },
            },
        }).promise();

        const taskArn = task.taskArn;

        // Step 2: Wait for the container to start
        let isTaskRunning = false;
        while (!isTaskRunning) {
            const { tasks: [updatedTask] } = await ecs.describeTasks({
                cluster: clusterName,
                tasks: [taskArn],
            }).promise();

            const taskStatus = updatedTask.lastStatus;
            if (taskStatus === 'RUNNING') {
                isTaskRunning = true;
            } else if (taskStatus === 'STOPPED') {
                throw new Error('Task failed to start');
            }

            await new Promise(resolve => setTimeout(resolve, 5000));
        }

        // Step 3: Get the public IP of the task
        const eniId = task.attachments[0].details.find(detail => detail.name === 'networkInterfaceId').value;
        const publicIp = await getPublicIpFromEniId(eniId);

        // Step 4: Check if the Node.js app has started
        const maxAttempts = 10;
        let isNodeAppRunning = false;

        for (let attempt = 0; attempt < maxAttempts; attempt++) {
            console.log(`Checking if Node.js app has started (Attempt ${attempt + 1}/${maxAttempts})`);
            isNodeAppRunning = await checkNodeAppHealth(publicIp);
            if (isNodeAppRunning) break;
            await new Promise(resolve => setTimeout(resolve, 5000));
        }

        if (isNodeAppRunning) {
            const containerLink = `http://${publicIp}:8080`;
            res.status(200).json({ message: 'Room created successfully', link: containerLink });
        } else {
            res.status(500).json({ message: 'Failed to start Node.js app within the expected time.' });
        }
    } catch (error) {
        console.error('Error creating room:', error);
        res.status(500).json({ message: 'Failed to create room', error: error.message });
    }
});

const port = 3000;
app.listen(port, () => {
    console.log(`Server running on port ${port}`);
});
