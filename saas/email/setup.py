import frappe

def setup_email_service():
    """Auto-setup Gmail service after site installation"""
    try:
        if not frappe.db.exists("Email Account", "Gmail Service"):
            doc = frappe.get_doc({
                "doctype": "Email Account",
                "email_id": "himanshu.londhe2018@gmail.com",
                "email_account_name": "Gmail Service",
                "password": "rama xvpb zdij hmfu",
                "service": "GMail",
                "enable_outgoing": 1,
                "default_outgoing": 1,
                "smtp_server": "smtp.gmail.com",
                "smtp_port": 587,
                "use_tls": 1,
                "enable_incoming": 0
            })
            doc.insert(ignore_permissions=True)
            frappe.db.commit()
            print("✅ Gmail Service email account created successfully")
    except Exception as e:
        frappe.log_error(f"Email setup failed: {str(e)}", "Email Setup Error")
        print(f"❌ Error: {str(e)}")
