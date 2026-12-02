-- Re-runnable: drops and recreates everything
DROP SCHEMA IF EXISTS hosp CASCADE;
DROP SCHEMA IF EXISTS icu CASCADE;
CREATE SCHEMA hosp;
CREATE SCHEMA icu;

CREATE TABLE hosp.patients (
    subject_id        INTEGER PRIMARY KEY,
    gender            TEXT,
    anchor_age        SMALLINT,
    anchor_year       SMALLINT,
    anchor_year_group TEXT,
    dod               DATE
);

CREATE TABLE hosp.admissions (
    subject_id           INTEGER NOT NULL,
    hadm_id              INTEGER PRIMARY KEY,
    admittime            TIMESTAMP NOT NULL,
    dischtime            TIMESTAMP,
    deathtime            TIMESTAMP,
    admission_type       TEXT,
    admit_provider_id    TEXT,
    admission_location   TEXT,
    discharge_location   TEXT,
    insurance            TEXT,
    language             TEXT,
    marital_status       TEXT,
    race                 TEXT,
    edregtime            TIMESTAMP,
    edouttime            TIMESTAMP,
    hospital_expire_flag SMALLINT
);

CREATE TABLE hosp.d_icd_diagnoses (
    icd_code    TEXT NOT NULL,
    icd_version SMALLINT NOT NULL,
    long_title  TEXT,
    PRIMARY KEY (icd_code, icd_version)
);

CREATE TABLE hosp.diagnoses_icd (
    subject_id  INTEGER NOT NULL,
    hadm_id     INTEGER NOT NULL,
    seq_num     SMALLINT,
    icd_code    TEXT,
    icd_version SMALLINT
);

CREATE TABLE hosp.transfers (
    subject_id  INTEGER NOT NULL,
    hadm_id     INTEGER,          -- can be empty for some transfers
    transfer_id INTEGER,
    eventtype   TEXT,
    careunit    TEXT,
    intime      TIMESTAMP,
    outtime     TIMESTAMP
);

CREATE TABLE icu.icustays (
    subject_id     INTEGER NOT NULL,
    hadm_id        INTEGER NOT NULL,
    stay_id        INTEGER PRIMARY KEY,
    first_careunit TEXT,
    last_careunit  TEXT,
    intime         TIMESTAMP,
    outtime        TIMESTAMP,
    los            DOUBLE PRECISION
);