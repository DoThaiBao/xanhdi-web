FROM tomcat:11.0-jdk21-temurin

ENV TZ=Asia/Ho_Chi_Minh
ENV CATALINA_OPTS="-Duser.timezone=Asia/Ho_Chi_Minh"

RUN sed -i 's/<Server port="8005" shutdown="SHUTDOWN">/<Server port="-1" shutdown="SHUTDOWN">/' /usr/local/tomcat/conf/server.xml
RUN rm -rf /usr/local/tomcat/webapps/*
COPY dist/datvathuexe.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]