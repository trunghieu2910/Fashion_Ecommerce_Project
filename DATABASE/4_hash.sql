USE Fashion;
GO

-- Required by SQL Server when table has filtered indexes / computed index dependencies.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- Backend HashUtil.md5 uses UTF-16LE; HASHBYTES on NVARCHAR is UTF-16LE.
UPDATE u
SET u.password = LOWER(CONVERT(VARCHAR(32), HASHBYTES('MD5', CONVERT(NVARCHAR(4000), u.password)), 2))
FROM Users u
WHERE u.password IS NOT NULL
  AND NOT (
        LEN(u.password) = 32
    AND u.password NOT LIKE '%[^0-9a-fA-F]%'
  );

SELECT
    COUNT(*) AS total_users,
    SUM(CASE WHEN LEN([password]) = 32 AND [password] NOT LIKE '%[^0-9a-f]%' THEN 1 ELSE 0 END) AS hashed_users,
    SUM(CASE WHEN LEN([password]) <> 32 OR [password] LIKE '%[^0-9a-f]%' THEN 1 ELSE 0 END) AS non_hashed_users
FROM Users;