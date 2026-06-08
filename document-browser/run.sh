#!/bin/bash

cat << 'EOF' > /app/server.py
from flask import Flask, send_file
import os
from docx import Document
from pptx import Presentation

app = Flask(__name__)
BASE = "/mnt/network_drive"

@app.route("/")
def root():
    return browse("")

@app.route("/browse/<path:subpath>")
def browse(subpath):
    full = os.path.join(BASE, subpath)
    if os.path.isdir(full):
        items = sorted(os.listdir(full))
        html = f"<h2>{full}</h2><ul>"
        for item in items:
            p = os.path.join(subpath, item)
            if os.path.isdir(os.path.join(BASE, p)):
                html += f'<li><b><a href="/browse/{p}">{item}/</a></b></li>'
            else:
                html += f'<li><a href="/view/{p}">{item}</a></li>'
        html += "</ul>"
        return html
    return "Not a directory"

@app.route("/view/<path:subpath>")
def view(subpath):
    full = os.path.join(BASE, subpath)
    ext = full.lower().split(".")[-1]

    if ext == "txt":
        with open(full, "r", errors="ignore") as f:
            content = f.read().replace("\n", "<br>")
        return f"<pre>{content}</pre>"

    if ext == "pdf":
        return f'<embed src="/raw/{subpath}" width="100%" height="100%"/>'

    if ext == "docx":
        doc = Document(full)
        html = "<h3>DOCX Preview</h3>"
        for p in doc.paragraphs:
            html += p.text + "<br>"
        return html

    if ext == "pptx":
        pres = Presentation(full)
        html = "<h3>PPTX Preview</h3>"
        for i, slide in enumerate(pres.slides):
            html += f"<h4>Slide {i+1}</h4>"
            for shape in slide.shapes:
                if hasattr(shape, "text"):
                    html += shape.text + "<br>"
        return html

    return "Unsupported file type"

@app.route("/raw/<path:subpath>")
def raw(subpath):
    return send_file(os.path.join(BASE, subpath))
EOF

python3 /app/server.py --host=0.0.0.0 --port=8099







