FROM python:3.11-slim

RUN pip install flask python-docx python-pptx

WORKDIR /app
COPY run.sh /app/run.sh
RUN chmod +x /app/run.sh

EXPOSE 8099

CMD ["/app/run.sh"]







