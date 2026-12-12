# PRIVACY POLICY (SaaS CLOUD EDITION)
**Cloud Service: «Linux Kernel & SecOps 3D Lab Cloud» (`linux_kernel_3d`)**

> **Effective Date:** December 12, 2026  
> **Data Controller:** Service Owner / Individual Software Developer (hereinafter **"Controller"** or **"We"**)  
> **Compliance Framework:** General Data Protection Regulation (EU GDPR) & International Privacy Standards  

---

## 1. Introduction & Scope
1.1. This Privacy Policy describes how we collect, process, store, and protect personal data when you access and use the **Linux Kernel & SecOps 3D Lab Cloud** platform (the **"Service"**).  
1.2. The Service operates under a Software-as-a-Service (SaaS) model, providing users with remote browser or client access to ephemeral, isolated GNU/Linux virtual containers running the Luanti engine and the `linux_kernel_3d` visualization module for interactive kernel architecture and SecOps training.  
1.3. By creating an account or launching a cloud lab session, you acknowledge that you have read and understood this Privacy Policy.

## 2. Categories of Data, Purposes & Legal Bases (GDPR Art. 6)

| Purpose of Processing | Data Categories Collected | Legal Basis (GDPR) | Retention Period |
| :--- | :--- | :--- | :--- |
| **Account Registration & Authentication** | Email address, username/handle, salted password hash | Performance of a Contract (Art. 6(1)(b)) | Until account deletion by the User |
| **Cloud Lab Provisioning & Telemetry** | IP address, session timestamps, in-lab commands (`/kernel`, `/sec_lab`), container resource metrics | Performance of a Contract & Legitimate Interests (Security, Art. 6(1)(b), (f)) | 30 calendar days post-session |
| **Subscription Billing & Invoicing** | Transaction ID, payment status, amount, billing date (payment card details are processed exclusively by PCI-DSS certified payment processors) | Legal Obligation & Contract Performance (Art. 6(1)(b), (c)) | 5 years (statutory tax/accounting rules) |
| **Essential Cookies & Service Analytics** | Session cookies, browser User-Agent, screen resolution, anonymized error logs | Consent for non-essential cookies (Art. 6(1)(a)); Legitimate Interest for strictly necessary cookies | Until consent withdrawal or browser cookie clearance |

## 3. Ephemeral Sandbox Architecture & Lab Data
3.1. Upon initiating a cloud lab session, the Service spins up an **isolated, ephemeral virtual container** running a synthetic GNU/Linux environment.  
3.2. Real-time `/proc` process graphs and `/proc/net` socket visualizations inside the 3D environment reflect solely the isolated cloud container state and **never access or scan your local personal device**.  
3.3. **Prohibition on Third-Party Personal Data:** You are strictly prohibited from uploading, inputting, or processing third-party personal data, trade secrets, or sensitive confidential information inside the cloud lab environment. All container storage is automatically purged upon session termination.

## 4. Data Sharing & Sub-Processors
4.1. We do not sell, rent, or monetize your personal data. We share data only with vetted infrastructure and payment sub-processors bound by Data Processing Agreements (DPAs):
* **Cloud Infrastructure & Hosting Providers:** For provisioning isolated virtual lab containers and encrypted databases.
* **Payment Processors:** For secure subscription billing and tax receipt generation.
* **Law Enforcement / Regulatory Authorities:** Only when strictly required by valid legal process or applicable law.

## 5. Technical & Organizational Security Measures (GDPR Art. 32)
We implement industry-standard security controls to safeguard user data against unauthorized access or disclosure:
* end-to-end encryption in transit using **TLS 1.3 (HTTPS)** and encrypted lab streaming tunnels;
* cryptographic password hashing using modern salted algorithms (e.g., Argon2id / bcrypt);
* strict network namespace and filesystem isolation between user lab containers;
* automated container destruction after session expiration and continuous security patching.

## 6. Your Privacy Rights & Contact Information
6.1. Depending on your jurisdiction (including under the GDPR and CCPA/CPRA), you have the right to:
* **Access & Portability:** Request a copy of your personal data in a structured, machine-readable format;
* **Rectification & Erasure:** Update inaccurate profile details or request complete deletion of your account ("Right to be Forgotten");
* **Restriction & Objection:** Object to processing based on legitimate interests or withdraw cookie consent at any time.

6.2. To exercise any of these rights, please submit a request to the privacy contact email listed on the Service website. We respond to all verified privacy requests within **30 calendar days** (or shorter statutory deadlines where applicable).
