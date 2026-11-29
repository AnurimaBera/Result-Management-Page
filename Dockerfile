FROM tomcat:10.1-jdk17-temurin

RUN rm -rf /usr/local/tomcat/webapps/*

WORKDIR /usr/local/tomcat/webapps/ROOT

COPY . .

RUN mkdir -p WEB-INF/classes

RUN javac -cp "/usr/local/tomcat/lib/servlet-api.jar" \
    -d WEB-INF/classes \
    src/com/resulthub/DBConnection.java \
    src/com/resulthub/ResultServlet.java

EXPOSE 8080