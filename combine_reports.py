import os
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Preformatted
from bs4 import BeautifulSoup

def add_text_report(story, filepath, title):
    styles = getSampleStyleSheet()
    story.append(Paragraph(f"=== {title} ===", styles["Heading2"]))
    story.append(Spacer(1, 10))
    with open(filepath, "r", errors="ignore") as f:
        content = f.read()
    story.append(Preformatted(content, styles["Code"]))
    story.append(Spacer(1, 20))

def add_html_report(story, filepath, title):
    styles = getSampleStyleSheet()
    story.append(Paragraph(f"=== {title} ===", styles["Heading2"]))
    story.append(Spacer(1, 10))
    with open(filepath, "r", errors="ignore") as f:
        html = f.read()
    soup = BeautifulSoup(html, "html.parser")
    text = soup.get_text()
    story.append(Preformatted(text, styles["Code"]))
    story.append(Spacer(1, 20))

def combine_reports(report_dir, output_file="combined_report.pdf"):
    styles = getSampleStyleSheet()
    story = []

    story.append(Paragraph("Odoo Vulnerability Assessment Report", styles["Title"]))
    story.append(Spacer(1, 20))

    mapping = {
        "nmap.txt": "Nmap Scan (Network & Services)",
        "nikto.txt": "Nikto Scan (Web Server)",
        "bandit.txt": "Bandit Scan (Python Source Code)",
        "safety.txt": "Safety Scan (Dependencies)",
        "zap_report.html": "OWASP ZAP Report (Web Application)"
    }

    for filename, title in mapping.items():
        filepath = os.path.join(report_dir, filename)
        if os.path.exists(filepath):
            if filename.endswith(".html"):
                add_html_report(story, filepath, title)
            else:
                add_text_report(story, filepath, title)
        else:
            story.append(Paragraph(f"[!] {title}: File not found", styles["Normal"]))
            story.append(Spacer(1, 20))

    doc = SimpleDocTemplate(output_file, pagesize=A4)
    doc.build(story)
    print(f"[+] Combined PDF report generated: {output_file}")

if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="Combine VA Scan Reports into PDF")
    parser.add_argument("report_dir", help="Directory containing VA scan reports")
    parser.add_argument("-o", "--output", default="combined_report.pdf", help="Output PDF file")
    args = parser.parse_args()

    combine_reports(args.report_dir, args.output)
