#!/bin/bash

### Get the latest bug fixes and security updates by updating the software on your EC2 instance
yum update -y
yum install httpd -y
systemctl start httpd
systemctl enable httpd

echo "<h1>Hello World from $(hostname -f)</h1>" > /var/www/html/index.html
echo "<h2>You have successfully hit your EC2 instance from either your ALB or CloudFront distribution!</h2>" >> /var/www/html/index.html

echo `date` > /test.txt
echo -e "This is just a test string\n ${random_string}" >> /test.txt
