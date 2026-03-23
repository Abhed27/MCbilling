FROM tomcat:9.0

# Copy MySQL JDBC driver into Tomcat
COPY mysql-connector-java-8.0.28.jar /usr/local/tomcat/lib/

# Copy JSON library for parsing cart data
COPY json-20240303.jar /usr/local/tomcat/lib/

# Copy application files
COPY app /usr/local/tomcat/webapps/ROOT

EXPOSE 8080

