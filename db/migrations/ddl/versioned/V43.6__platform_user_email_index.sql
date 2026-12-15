-- DDL V43.6: platform.platform_user (index)
-- Source: PRODUCTOPS-19

-- Looking up a user by the start of an e-mail address (choosing a tenant owner).
CREATE INDEX ix_platform_user_email ON platform.platform_user(lower(email) text_pattern_ops);
