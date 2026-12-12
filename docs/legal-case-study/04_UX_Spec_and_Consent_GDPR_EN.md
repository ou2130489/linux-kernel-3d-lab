# UX Integration Spec (Legal Design) & Data Processing Consent (GDPR)
**Cloud Platform: «Linux Kernel & SecOps 3D Lab Cloud» (`linux_kernel_3d`)**

> **Document Status:** Sample / Template Compliance Pack for Cloud SaaS Edition  
> **Playbook Stage:** Stage 4 — UX Integration & Verifiable Consent Audit Logging

---

## Part I. Technical Specification for Frontend & Backend Engineers

To ensure enforceable contract formation (clickwrap acceptance) and verifiable user consent under GDPR Art. 7, the user interface and backend of the `linux_kernel_3d` cloud platform must implement the following controls:

### 1. Registration & Checkout Checkboxes (Strictly UNCHECKED by default)
* `[ ]` I agree to the [Terms of Service](#) and [Acceptable Use Policy (AUP)](#).
* `[ ]` I have read the [Privacy Policy](#) and consent to the processing of my personal data as described in the [Data Processing Consent](#).
* `[ ]` I would like to receive product updates and educational newsletters *(optional checkbox; must not block registration)*.

### 2. Cookie Consent Banner Copy
> "We use strictly necessary cookies to run isolated cloud lab sessions and optional analytics cookies to improve our interface. By clicking **Accept All**, you consent to analytics cookies in accordance with our Privacy Policy. **[Accept All]** | **[Essential Only]**"

### 3. Database Audit Log Schema (`user_legal_consents`)

| Column Name | Data Type | Purpose & Evidentiary Value |
| :--- | :--- | :--- |
| `consent_id` | `UUID` (PK) | Unique identifier of the consent event record. |
| `user_id` | `UUID` (FK) | Foreign key referencing the registered user account. |
| `doc_type` | `VARCHAR(32)` | Document category (`TOS_SAAS`, `GDPR_CONSENT`, `MARKETING`). |
| `doc_version_hash` | `VARCHAR(64)` | SHA-256 hash of the exact legal text active at the time of click. |
| `accepted_at` | `TIMESTAMPTZ` | Exact UTC server timestamp when the checkbox was submitted. |
| `client_ip` | `INET` | Client IP address captured during the acceptance request. |
| `user_agent` | `TEXT` | Client browser/OS User-Agent string. |

---

## Part II. Explicit Data Processing Consent (GDPR Art. 6(1)(a) & Art. 7)

By checking the consent box and registering an account on **«Linux Kernel & SecOps 3D Lab Cloud»**, you freely, specifically, informedly, and unambiguously consent to the processing of your personal data by the Data Controller — **[Full Name], Independent Software Developer** (jurisdiction: Nizhny Novgorod, Russian Federation; privacy contact: `privacy@linuxkernel3d.ru`) — under the following terms:

1. **Categories of Personal Data:** Email address, username/handle, IP address, cookie identifiers, browser/device metadata (User-Agent), and session command logs executed inside ephemeral sandbox containers.
2. **Purposes of Processing:** Account creation and authentication; provisioning isolated GNU/Linux virtual lab containers; enforcing sandbox security and Acceptable Use Policy (AUP); and delivering transactional receipts.
3. **Processing Operations:** Collection, recording, organization, storage, retrieval, transmission (limited to transaction IDs shared with PCI-DSS payment processors), restriction, and automated erasure upon session expiration or account deletion.
4. **Right to Withdraw Consent:** You may withdraw this consent at any time without affecting the lawfulness of processing based on consent before its withdrawal. To withdraw consent or request full account erasure ("Right to be Forgotten"), send an email to `privacy@linuxkernel3d.ru`. All personal data will be permanently erased within **30 calendar days** (or shorter statutory deadlines).
