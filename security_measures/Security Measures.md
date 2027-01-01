# Security Measures

## Security and Least Privilege

Database security protects data by controlling who can connect, what database objects they can access, and which actions they are allowed to perform. The Brightlearn project applies the principle of least privilege: users receive only the permissions required for their work and are denied unnecessary capabilities, such as deleting or viewing sensitive warehouse data.

The Data Engineer role uses the administrator login to control access points. Administrative access is used to configure database users and role memberships, assign read-only access, apply data masking, and deny restricted operations. Data analysts and data scientists should not receive administrative privileges; they receive only the access needed to complete their assigned tasks.

## Data Analyst Access

The data analyst login was tested against destructive and read-only operations. The drop-table attempt failed because the login does not have permission to delete warehouse objects.

![Data analyst drop-table failure](security_screenshots/1.data_analyst_drop-fail.png)

The data analyst database user is assigned the `db_datareader` role, which permits reads through the warehouse but does not grant write or administrative access.

![Data analyst db_datareader role assignment](security_screenshots/2.data_analyst_datareader_only.png)

Dynamic data masking is applied to the analyst view of customer email values. The email addresses are masked, so the analyst can use the data for analysis without seeing the complete sensitive values.

![Masked customer email results for the data analyst](security_screenshots/3.data_analyst_masked.png)

## Data Scientist Access

The data scientist login was also tested against a destructive operation. The attempted table deletion failed, confirming that object removal is not included in its required permissions.

![Data scientist drop-table failure](security_screenshots/4.data_scientist_drop-failed.png)

The data scientist database user is assigned only the `db_datareader` role. This role provides read access for analytical work without granting permissions to alter or remove database objects.

![Data scientist db_datareader role assignment](security_screenshots/5.data_scientist_datareader_only.png)

Dynamic data masking also protects sensitive fields from the data scientist. In the masked result set, customer phone numbers retain only the permitted partial display format, while email addresses remain masked.

![Masked customer data for the data scientist](security_screenshots/6.data_scientist_masked.png)

## Database-Level Restrictions

Database-level restrictions further separate users from databases they do not need to access. The screenshots show the data analyst and data scientist sessions being unable to access the staging warehouse database and the restricted database not being visible or accessible as required.

![Data analyst database access restriction from Object Explorer](security_screenshots/7.data_analyst_database_restriction.png)

![Additional data analyst database access restriction message](security_screenshots/8.data_analyst_database_restriction.png)

## Implemented Controls

The security implementation combines SQL Server role membership, dynamic data masking, and explicit denial of privilege:

- `db_datareader` grants both low-privilege users the ability to read data.
- Dynamic data masking hides customer email values and partially masks customer phone numbers.
- `DENY UNMASK` prevents the data analyst and data scientist users from revealing the original masked values.
- Unrestricted DDL capabilities are withheld, preventing users from dropping tables or otherwise changing warehouse objects.
- Database access is limited so users cannot reach databases outside their assigned role.

The supporting scripts are [1.data_masking.sql](sql_script/1.data_masking.sql) and [2.deny_umask.sql](sql_script/2.deny_umask.sql).

## Security Outcome

This layered approach protects confidential data while preserving approved analytical use. The Data Engineer, using the admin login, maintains control over access points and user permissions. The analyst and scientist accounts operate with least-privilege access, while sensitive values remain masked and restricted operations are denied.
