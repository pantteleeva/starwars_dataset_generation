--
-- PostgreSQL database dump
--

-- Dumped from database version 13.8
-- Dumped by pg_dump version 13.8

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: postgis; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;


--
-- Name: EXTENSION postgis; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis IS 'PostGIS geometry and geography spatial types and functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: artifact; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.artifact (
    id integer NOT NULL,
    name_origin character varying(255),
    name_rus character varying(255) NOT NULL,
    description text,
    latitude numeric(9,6) NOT NULL,
    longitude numeric(9,6) NOT NULL,
    image_url text,
    owner character varying(255),
    crystal character varying(255),
    material character varying(255),
    id_era integer,
    id_type integer,
    id_settlement integer,
    code character varying(20),
    geom public.geography(Point,4326),
    CONSTRAINT chk_artifact_coords CHECK ((((latitude >= ('-90'::integer)::numeric) AND (latitude <= (90)::numeric)) AND ((longitude >= ('-180'::integer)::numeric) AND (longitude <= (180)::numeric))))
);


ALTER TABLE public.artifact OWNER TO postgres;

--
-- Name: TABLE artifact; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.artifact IS 'Артефакт';


--
-- Name: COLUMN artifact.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.id IS 'уникальный идентификатор';


--
-- Name: COLUMN artifact.name_origin; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.name_origin IS 'название оригинальное';


--
-- Name: COLUMN artifact.name_rus; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.name_rus IS 'название рус';


--
-- Name: COLUMN artifact.description; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.description IS 'описание';


--
-- Name: COLUMN artifact.latitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.latitude IS 'широта';


--
-- Name: COLUMN artifact.longitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.longitude IS 'долгота';


--
-- Name: COLUMN artifact.image_url; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.image_url IS 'изображение url';


--
-- Name: COLUMN artifact.owner; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.owner IS 'владелец';


--
-- Name: COLUMN artifact.crystal; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.crystal IS 'кристалл';


--
-- Name: COLUMN artifact.material; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.material IS 'материал';


--
-- Name: COLUMN artifact.id_era; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.id_era IS 'уникальный идентификатор эпохи';


--
-- Name: COLUMN artifact.id_type; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.id_type IS 'уникальный идентификатор тип';


--
-- Name: COLUMN artifact.id_settlement; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact.id_settlement IS 'уникальный идентификатор населенного пункта';


--
-- Name: artifact_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.artifact_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.artifact_id_seq OWNER TO postgres;

--
-- Name: artifact_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.artifact_id_seq OWNED BY public.artifact.id;


--
-- Name: artifact_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.artifact_type (
    id integer NOT NULL,
    name character varying(255)
);


ALTER TABLE public.artifact_type OWNER TO postgres;

--
-- Name: TABLE artifact_type; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.artifact_type IS 'тип артефакта';


--
-- Name: COLUMN artifact_type.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact_type.id IS 'уникальный идентификатор';


--
-- Name: COLUMN artifact_type.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.artifact_type.name IS 'название';


--
-- Name: artifact_type_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.artifact_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.artifact_type_id_seq OWNER TO postgres;

--
-- Name: artifact_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.artifact_type_id_seq OWNED BY public.artifact_type.id;


--
-- Name: character; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."character" (
    id integer NOT NULL,
    name_origin character varying(150),
    name_rus character varying(150) NOT NULL,
    description text,
    latitude numeric(9,6) NOT NULL,
    longitude numeric(9,6) NOT NULL,
    image_url text,
    id_lightsaber_color integer,
    id_fraction integer,
    id_kind integer,
    id_class integer,
    id_settlement integer,
    code character varying(20),
    geom public.geography(Point,4326),
    CONSTRAINT chk_character_coords CHECK ((((latitude >= ('-90'::integer)::numeric) AND (latitude <= (90)::numeric)) AND ((longitude >= ('-180'::integer)::numeric) AND (longitude <= (180)::numeric))))
);


ALTER TABLE public."character" OWNER TO postgres;

--
-- Name: TABLE "character"; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public."character" IS 'персонаж';


--
-- Name: COLUMN "character".id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".id IS 'уникальный идентификатор';


--
-- Name: COLUMN "character".name_origin; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".name_origin IS 'имя оригинальное';


--
-- Name: COLUMN "character".name_rus; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".name_rus IS 'имя рус';


--
-- Name: COLUMN "character".description; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".description IS 'описание';


--
-- Name: COLUMN "character".latitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".latitude IS 'широта';


--
-- Name: COLUMN "character".longitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".longitude IS 'долгота';


--
-- Name: COLUMN "character".image_url; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".image_url IS 'изображение url';


--
-- Name: COLUMN "character".id_lightsaber_color; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".id_lightsaber_color IS 'уникальный идентификатор цвета меча';


--
-- Name: COLUMN "character".id_fraction; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".id_fraction IS 'уникальный идентификатор фракции';


--
-- Name: COLUMN "character".id_kind; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".id_kind IS 'уникальный идентификатор вида';


--
-- Name: COLUMN "character".id_class; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".id_class IS 'уникальный идентификатор класса';


--
-- Name: COLUMN "character".id_settlement; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public."character".id_settlement IS 'уникальный идентификатор нп';


--
-- Name: character_class; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.character_class (
    id integer NOT NULL,
    name character varying(255)
);


ALTER TABLE public.character_class OWNER TO postgres;

--
-- Name: TABLE character_class; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.character_class IS 'класс персонажей';


--
-- Name: COLUMN character_class.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.character_class.id IS 'уникальный идентификатор';


--
-- Name: COLUMN character_class.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.character_class.name IS 'название';


--
-- Name: character_class_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.character_class_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.character_class_id_seq OWNER TO postgres;

--
-- Name: character_class_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.character_class_id_seq OWNED BY public.character_class.id;


--
-- Name: character_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.character_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.character_id_seq OWNER TO postgres;

--
-- Name: character_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.character_id_seq OWNED BY public."character".id;


--
-- Name: ers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ers (
    id integer NOT NULL,
    name character varying(255)
);


ALTER TABLE public.ers OWNER TO postgres;

--
-- Name: TABLE ers; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.ers IS 'эпоха';


--
-- Name: COLUMN ers.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.ers.id IS 'уникальный идентификатор';


--
-- Name: COLUMN ers.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.ers.name IS 'название';


--
-- Name: ers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.ers_id_seq OWNER TO postgres;

--
-- Name: ers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ers_id_seq OWNED BY public.ers.id;


--
-- Name: fraction; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fraction (
    id integer NOT NULL,
    name character varying(255)
);


ALTER TABLE public.fraction OWNER TO postgres;

--
-- Name: TABLE fraction; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.fraction IS 'фракции';


--
-- Name: COLUMN fraction.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.fraction.id IS 'уникальный идентификатор';


--
-- Name: COLUMN fraction.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.fraction.name IS 'название';


--
-- Name: fraction_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.fraction_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.fraction_id_seq OWNER TO postgres;

--
-- Name: fraction_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.fraction_id_seq OWNED BY public.fraction.id;


--
-- Name: kind; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.kind (
    id integer NOT NULL,
    name character varying(255)
);


ALTER TABLE public.kind OWNER TO postgres;

--
-- Name: TABLE kind; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.kind IS 'вид';


--
-- Name: COLUMN kind.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.kind.id IS 'уникальный идентификатор';


--
-- Name: COLUMN kind.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.kind.name IS 'название';


--
-- Name: kind_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.kind_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.kind_id_seq OWNER TO postgres;

--
-- Name: kind_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.kind_id_seq OWNED BY public.kind.id;


--
-- Name: lightsaber_color; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lightsaber_color (
    id integer NOT NULL,
    name_color character varying(255) NOT NULL
);


ALTER TABLE public.lightsaber_color OWNER TO postgres;

--
-- Name: TABLE lightsaber_color; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.lightsaber_color IS 'цвет светового меча';


--
-- Name: COLUMN lightsaber_color.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.lightsaber_color.id IS 'уникальный идентификатор';


--
-- Name: COLUMN lightsaber_color.name_color; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.lightsaber_color.name_color IS 'название цвета';


--
-- Name: lightsaber_color_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.lightsaber_color_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.lightsaber_color_id_seq OWNER TO postgres;

--
-- Name: lightsaber_color_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.lightsaber_color_id_seq OWNED BY public.lightsaber_color.id;


--
-- Name: manufacturer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.manufacturer (
    id integer NOT NULL,
    name character varying(255) NOT NULL
);


ALTER TABLE public.manufacturer OWNER TO postgres;

--
-- Name: TABLE manufacturer; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.manufacturer IS 'производитель';


--
-- Name: COLUMN manufacturer.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.manufacturer.id IS 'уникальный идентификатор';


--
-- Name: COLUMN manufacturer.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.manufacturer.name IS 'название';


--
-- Name: manufacturer_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.manufacturer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.manufacturer_id_seq OWNER TO postgres;

--
-- Name: manufacturer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.manufacturer_id_seq OWNED BY public.manufacturer.id;


--
-- Name: municipal_entity; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.municipal_entity (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    max_latitude numeric(9,6) NOT NULL,
    min_latitude numeric(9,6) NOT NULL,
    max_longitude numeric(9,6) NOT NULL,
    min_longitude numeric(9,6) NOT NULL,
    CONSTRAINT chk_municipal_lat CHECK ((((min_latitude >= ('-90'::integer)::numeric) AND (min_latitude <= (90)::numeric)) AND ((max_latitude >= ('-90'::integer)::numeric) AND (max_latitude <= (90)::numeric)) AND (min_latitude <= max_latitude))),
    CONSTRAINT chk_municipal_lon CHECK ((((min_longitude >= ('-180'::integer)::numeric) AND (min_longitude <= (180)::numeric)) AND ((max_longitude >= ('-180'::integer)::numeric) AND (max_longitude <= (180)::numeric)) AND (min_longitude <= max_longitude)))
);


ALTER TABLE public.municipal_entity OWNER TO postgres;

--
-- Name: TABLE municipal_entity; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.municipal_entity IS 'муниципальное образование';


--
-- Name: COLUMN municipal_entity.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.municipal_entity.id IS 'уникальный идентификатор';


--
-- Name: COLUMN municipal_entity.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.municipal_entity.name IS 'название';


--
-- Name: COLUMN municipal_entity.max_latitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.municipal_entity.max_latitude IS 'максимальная широта';


--
-- Name: COLUMN municipal_entity.min_latitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.municipal_entity.min_latitude IS 'минимальная широта';


--
-- Name: COLUMN municipal_entity.max_longitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.municipal_entity.max_longitude IS 'максимальная долгота';


--
-- Name: COLUMN municipal_entity.min_longitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.municipal_entity.min_longitude IS 'минимальная долгота';


--
-- Name: municipal_entity_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.municipal_entity_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.municipal_entity_id_seq OWNER TO postgres;

--
-- Name: municipal_entity_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.municipal_entity_id_seq OWNED BY public.municipal_entity.id;


--
-- Name: settlement; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.settlement (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    latitude numeric(9,6) NOT NULL,
    longitude numeric(9,6) NOT NULL,
    id_municipal_entity integer,
    geom public.geography(Point,4326),
    CONSTRAINT chk_settlement_coords CHECK ((((latitude >= ('-90'::integer)::numeric) AND (latitude <= (90)::numeric)) AND ((longitude >= ('-180'::integer)::numeric) AND (longitude <= (180)::numeric))))
);


ALTER TABLE public.settlement OWNER TO postgres;

--
-- Name: TABLE settlement; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.settlement IS 'населенный пункт';


--
-- Name: COLUMN settlement.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.settlement.id IS 'уникальный идентификатор';


--
-- Name: COLUMN settlement.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.settlement.name IS 'название';


--
-- Name: COLUMN settlement.latitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.settlement.latitude IS 'широта';


--
-- Name: COLUMN settlement.longitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.settlement.longitude IS 'долгота';


--
-- Name: COLUMN settlement.id_municipal_entity; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.settlement.id_municipal_entity IS 'уникальный идентификатор мо';


--
-- Name: settlement_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.settlement_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.settlement_id_seq OWNER TO postgres;

--
-- Name: settlement_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.settlement_id_seq OWNED BY public.settlement.id;


--
-- Name: starship; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.starship (
    id integer NOT NULL,
    name_origin character varying(255),
    name_rus character varying(255) NOT NULL,
    description text,
    latitude numeric(9,6) NOT NULL,
    longitude numeric(9,6) NOT NULL,
    image_url text,
    max_crew integer,
    min_crew integer,
    id_class integer,
    id_fraction integer,
    id_settlement integer,
    id_manufacturer integer,
    length numeric(12,2),
    code character varying(20),
    geom public.geography(Point,4326),
    CONSTRAINT chk_starship_coords CHECK ((((latitude >= ('-90'::integer)::numeric) AND (latitude <= (90)::numeric)) AND ((longitude >= ('-180'::integer)::numeric) AND (longitude <= (180)::numeric))))
);


ALTER TABLE public.starship OWNER TO postgres;

--
-- Name: TABLE starship; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.starship IS 'звездолет';


--
-- Name: COLUMN starship.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.id IS 'уникальный идентификатор';


--
-- Name: COLUMN starship.name_origin; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.name_origin IS 'название оригинальное';


--
-- Name: COLUMN starship.name_rus; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.name_rus IS 'название рус';


--
-- Name: COLUMN starship.description; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.description IS 'описание';


--
-- Name: COLUMN starship.latitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.latitude IS 'широта';


--
-- Name: COLUMN starship.longitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.longitude IS 'долгота';


--
-- Name: COLUMN starship.image_url; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.image_url IS 'изображение url';


--
-- Name: COLUMN starship.max_crew; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.max_crew IS 'экипаж макс';


--
-- Name: COLUMN starship.min_crew; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.min_crew IS 'экипаж мин';


--
-- Name: COLUMN starship.id_class; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.id_class IS 'уникальный идентификатор класса';


--
-- Name: COLUMN starship.id_fraction; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.id_fraction IS 'уникальный идентификатор фракции';


--
-- Name: COLUMN starship.id_settlement; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.id_settlement IS 'уникальный идентификатор населенного пункта';


--
-- Name: COLUMN starship.id_manufacturer; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.id_manufacturer IS 'уникальный идентификатор производителя';


--
-- Name: COLUMN starship.length; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship.length IS 'длина';


--
-- Name: starship_class; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.starship_class (
    id integer NOT NULL,
    name character varying(255) NOT NULL
);


ALTER TABLE public.starship_class OWNER TO postgres;

--
-- Name: TABLE starship_class; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.starship_class IS 'звездолет класс';


--
-- Name: COLUMN starship_class.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship_class.id IS 'уникальный идентификатор';


--
-- Name: COLUMN starship_class.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.starship_class.name IS 'название';


--
-- Name: starship_class_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.starship_class_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.starship_class_id_seq OWNER TO postgres;

--
-- Name: starship_class_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.starship_class_id_seq OWNED BY public.starship_class.id;


--
-- Name: starship_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.starship_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.starship_id_seq OWNER TO postgres;

--
-- Name: starship_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.starship_id_seq OWNED BY public.starship.id;


--
-- Name: transport; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.transport (
    id integer NOT NULL,
    name_origin character varying(150),
    name_rus character varying(150) NOT NULL,
    description text,
    latitude numeric(9,6) NOT NULL,
    longitude numeric(9,6) NOT NULL,
    image_url text,
    crew integer,
    manufacturer integer,
    id_class integer,
    id_settlement integer,
    code character varying(20),
    geom public.geography(Point,4326),
    CONSTRAINT chk_transport_coords CHECK ((((latitude >= ('-90'::integer)::numeric) AND (latitude <= (90)::numeric)) AND ((longitude >= ('-180'::integer)::numeric) AND (longitude <= (180)::numeric))))
);


ALTER TABLE public.transport OWNER TO postgres;

--
-- Name: TABLE transport; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.transport IS 'транспорт';


--
-- Name: COLUMN transport.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.id IS 'уникальный идентификатор';


--
-- Name: COLUMN transport.name_origin; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.name_origin IS 'имя оригинальное';


--
-- Name: COLUMN transport.name_rus; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.name_rus IS 'имя рус';


--
-- Name: COLUMN transport.description; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.description IS 'описание';


--
-- Name: COLUMN transport.latitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.latitude IS 'широта';


--
-- Name: COLUMN transport.longitude; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.longitude IS 'долгота';


--
-- Name: COLUMN transport.image_url; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.image_url IS 'изображение url';


--
-- Name: COLUMN transport.crew; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.crew IS 'экипаж';


--
-- Name: COLUMN transport.manufacturer; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.manufacturer IS 'уникальный идентификатор производителя';


--
-- Name: COLUMN transport.id_class; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.id_class IS 'уникальный идентификатор класса';


--
-- Name: COLUMN transport.id_settlement; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport.id_settlement IS 'уникальный идентификатор нп';


--
-- Name: transport_class; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.transport_class (
    id integer NOT NULL,
    name character varying(255) NOT NULL
);


ALTER TABLE public.transport_class OWNER TO postgres;

--
-- Name: TABLE transport_class; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.transport_class IS 'транспорт класс';


--
-- Name: COLUMN transport_class.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport_class.id IS 'уникальный идентификатор';


--
-- Name: COLUMN transport_class.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.transport_class.name IS 'название';


--
-- Name: transport_class_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.transport_class_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.transport_class_id_seq OWNER TO postgres;

--
-- Name: transport_class_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.transport_class_id_seq OWNED BY public.transport_class.id;


--
-- Name: transport_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.transport_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.transport_id_seq OWNER TO postgres;

--
-- Name: transport_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.transport_id_seq OWNED BY public.transport.id;


--
-- Name: weapon; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.weapon (
    id integer NOT NULL,
    name character varying(255) NOT NULL
);


ALTER TABLE public.weapon OWNER TO postgres;

--
-- Name: TABLE weapon; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.weapon IS 'оружие';


--
-- Name: COLUMN weapon.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.weapon.id IS 'уникальный идентификатор';


--
-- Name: COLUMN weapon.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.weapon.name IS 'название';


--
-- Name: weapon_character; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.weapon_character (
    id integer NOT NULL,
    id_weapon integer NOT NULL,
    id_character integer NOT NULL
);


ALTER TABLE public.weapon_character OWNER TO postgres;

--
-- Name: TABLE weapon_character; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.weapon_character IS 'связь оружие и персонаж';


--
-- Name: COLUMN weapon_character.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.weapon_character.id IS 'уникальный идентификатор';


--
-- Name: COLUMN weapon_character.id_weapon; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.weapon_character.id_weapon IS 'уникальный идентификатор оружия';


--
-- Name: COLUMN weapon_character.id_character; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.weapon_character.id_character IS 'уникальный идентификатор персонажа';


--
-- Name: weapon_character_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.weapon_character_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.weapon_character_id_seq OWNER TO postgres;

--
-- Name: weapon_character_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.weapon_character_id_seq OWNED BY public.weapon_character.id;


--
-- Name: weapon_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.weapon_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.weapon_id_seq OWNER TO postgres;

--
-- Name: weapon_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.weapon_id_seq OWNED BY public.weapon.id;


--
-- Name: weapon_transport; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.weapon_transport (
    id integer NOT NULL,
    id_weapon integer NOT NULL,
    id_transport integer NOT NULL
);


ALTER TABLE public.weapon_transport OWNER TO postgres;

--
-- Name: TABLE weapon_transport; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.weapon_transport IS 'связь оружие и транспорт';


--
-- Name: COLUMN weapon_transport.id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.weapon_transport.id IS 'уникальный идентификатор';


--
-- Name: COLUMN weapon_transport.id_weapon; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.weapon_transport.id_weapon IS 'уникальный идентификатор оружия';


--
-- Name: COLUMN weapon_transport.id_transport; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.weapon_transport.id_transport IS 'уникальный идентификатор транспорта';


--
-- Name: weapon_transport_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.weapon_transport_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.weapon_transport_id_seq OWNER TO postgres;

--
-- Name: weapon_transport_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.weapon_transport_id_seq OWNED BY public.weapon_transport.id;


--
-- Name: artifact id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.artifact ALTER COLUMN id SET DEFAULT nextval('public.artifact_id_seq'::regclass);


--
-- Name: artifact_type id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.artifact_type ALTER COLUMN id SET DEFAULT nextval('public.artifact_type_id_seq'::regclass);


--
-- Name: character id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."character" ALTER COLUMN id SET DEFAULT nextval('public.character_id_seq'::regclass);


--
-- Name: character_class id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.character_class ALTER COLUMN id SET DEFAULT nextval('public.character_class_id_seq'::regclass);


--
-- Name: ers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ers ALTER COLUMN id SET DEFAULT nextval('public.ers_id_seq'::regclass);


--
-- Name: fraction id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fraction ALTER COLUMN id SET DEFAULT nextval('public.fraction_id_seq'::regclass);


--
-- Name: kind id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kind ALTER COLUMN id SET DEFAULT nextval('public.kind_id_seq'::regclass);


--
-- Name: lightsaber_color id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lightsaber_color ALTER COLUMN id SET DEFAULT nextval('public.lightsaber_color_id_seq'::regclass);


--
-- Name: manufacturer id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.manufacturer ALTER COLUMN id SET DEFAULT nextval('public.manufacturer_id_seq'::regclass);


--
-- Name: municipal_entity id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.municipal_entity ALTER COLUMN id SET DEFAULT nextval('public.municipal_entity_id_seq'::regclass);


--
-- Name: settlement id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.settlement ALTER COLUMN id SET DEFAULT nextval('public.settlement_id_seq'::regclass);


--
-- Name: starship id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.starship ALTER COLUMN id SET DEFAULT nextval('public.starship_id_seq'::regclass);


--
-- Name: starship_class id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.starship_class ALTER COLUMN id SET DEFAULT nextval('public.starship_class_id_seq'::regclass);


--
-- Name: transport id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transport ALTER COLUMN id SET DEFAULT nextval('public.transport_id_seq'::regclass);


--
-- Name: transport_class id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transport_class ALTER COLUMN id SET DEFAULT nextval('public.transport_class_id_seq'::regclass);


--
-- Name: weapon id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon ALTER COLUMN id SET DEFAULT nextval('public.weapon_id_seq'::regclass);


--
-- Name: weapon_character id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon_character ALTER COLUMN id SET DEFAULT nextval('public.weapon_character_id_seq'::regclass);


--
-- Name: weapon_transport id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon_transport ALTER COLUMN id SET DEFAULT nextval('public.weapon_transport_id_seq'::regclass);


--
-- Name: artifact artifact_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.artifact
    ADD CONSTRAINT artifact_code_key UNIQUE (code);


--
-- Name: artifact artifact_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.artifact
    ADD CONSTRAINT artifact_pkey PRIMARY KEY (id);


--
-- Name: artifact_type artifact_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.artifact_type
    ADD CONSTRAINT artifact_type_pkey PRIMARY KEY (id);


--
-- Name: character_class character_class_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.character_class
    ADD CONSTRAINT character_class_pkey PRIMARY KEY (id);


--
-- Name: character character_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."character"
    ADD CONSTRAINT character_code_key UNIQUE (code);


--
-- Name: character character_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."character"
    ADD CONSTRAINT character_pkey PRIMARY KEY (id);


--
-- Name: ers ers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ers
    ADD CONSTRAINT ers_pkey PRIMARY KEY (id);


--
-- Name: fraction fraction_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fraction
    ADD CONSTRAINT fraction_pkey PRIMARY KEY (id);


--
-- Name: kind kind_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kind
    ADD CONSTRAINT kind_pkey PRIMARY KEY (id);


--
-- Name: lightsaber_color lightsaber_color_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lightsaber_color
    ADD CONSTRAINT lightsaber_color_pkey PRIMARY KEY (id);


--
-- Name: manufacturer manufacturer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.manufacturer
    ADD CONSTRAINT manufacturer_pkey PRIMARY KEY (id);


--
-- Name: municipal_entity municipal_entity_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.municipal_entity
    ADD CONSTRAINT municipal_entity_pkey PRIMARY KEY (id);


--
-- Name: settlement settlement_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.settlement
    ADD CONSTRAINT settlement_pkey PRIMARY KEY (id);


--
-- Name: starship_class starship_class_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.starship_class
    ADD CONSTRAINT starship_class_pkey PRIMARY KEY (id);


--
-- Name: starship starship_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.starship
    ADD CONSTRAINT starship_code_key UNIQUE (code);


--
-- Name: starship starship_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.starship
    ADD CONSTRAINT starship_pkey PRIMARY KEY (id);


--
-- Name: transport_class transport_class_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transport_class
    ADD CONSTRAINT transport_class_pkey PRIMARY KEY (id);


--
-- Name: transport transport_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transport
    ADD CONSTRAINT transport_code_key UNIQUE (code);


--
-- Name: transport transport_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transport
    ADD CONSTRAINT transport_pkey PRIMARY KEY (id);


--
-- Name: artifact_type uq_artifact_type_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.artifact_type
    ADD CONSTRAINT uq_artifact_type_name UNIQUE (name);


--
-- Name: character_class uq_character_class_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.character_class
    ADD CONSTRAINT uq_character_class_name UNIQUE (name);


--
-- Name: ers uq_ers_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ers
    ADD CONSTRAINT uq_ers_name UNIQUE (name);


--
-- Name: fraction uq_fraction_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fraction
    ADD CONSTRAINT uq_fraction_name UNIQUE (name);


--
-- Name: kind uq_kind_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kind
    ADD CONSTRAINT uq_kind_name UNIQUE (name);


--
-- Name: lightsaber_color uq_lightsaber_color_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lightsaber_color
    ADD CONSTRAINT uq_lightsaber_color_name UNIQUE (name_color);


--
-- Name: manufacturer uq_manufacturer_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.manufacturer
    ADD CONSTRAINT uq_manufacturer_name UNIQUE (name);


--
-- Name: municipal_entity uq_municipal_entity_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.municipal_entity
    ADD CONSTRAINT uq_municipal_entity_name UNIQUE (name);


--
-- Name: settlement uq_settlement_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.settlement
    ADD CONSTRAINT uq_settlement_name UNIQUE (name);


--
-- Name: starship_class uq_starship_class_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.starship_class
    ADD CONSTRAINT uq_starship_class_name UNIQUE (name);


--
-- Name: transport_class uq_transport_class_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transport_class
    ADD CONSTRAINT uq_transport_class_name UNIQUE (name);


--
-- Name: weapon_character uq_weapon_character; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon_character
    ADD CONSTRAINT uq_weapon_character UNIQUE (id_weapon, id_character);


--
-- Name: weapon uq_weapon_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon
    ADD CONSTRAINT uq_weapon_name UNIQUE (name);


--
-- Name: weapon_transport uq_weapon_transport; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon_transport
    ADD CONSTRAINT uq_weapon_transport UNIQUE (id_weapon, id_transport);


--
-- Name: weapon_character weapon_character_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon_character
    ADD CONSTRAINT weapon_character_pkey PRIMARY KEY (id);


--
-- Name: weapon weapon_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon
    ADD CONSTRAINT weapon_pkey PRIMARY KEY (id);


--
-- Name: weapon_transport weapon_transport_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon_transport
    ADD CONSTRAINT weapon_transport_pkey PRIMARY KEY (id);


--
-- Name: idx_geo_art_fk; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_art_fk ON public.artifact USING btree (id_settlement, id_type, id_era);


--
-- Name: idx_geo_art_geom; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_art_geom ON public.artifact USING gist (geom);


--
-- Name: idx_geo_art_geom_geometry; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_art_geom_geometry ON public.artifact USING gist (((geom)::public.geometry));


--
-- Name: idx_geo_char_fk; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_char_fk ON public."character" USING btree (id_settlement, id_fraction, id_class, id_kind);


--
-- Name: idx_geo_char_geom; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_char_geom ON public."character" USING gist (geom);


--
-- Name: idx_geo_char_geom_geometry; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_char_geom_geometry ON public."character" USING gist (((geom)::public.geometry));


--
-- Name: idx_geo_settlement_geom; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_settlement_geom ON public.settlement USING gist (geom);


--
-- Name: idx_geo_settlement_geom_geometry; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_settlement_geom_geometry ON public.settlement USING gist (((geom)::public.geometry));


--
-- Name: idx_geo_settlement_mun; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_settlement_mun ON public.settlement USING btree (id_municipal_entity);


--
-- Name: idx_geo_ship_fk; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_ship_fk ON public.starship USING btree (id_settlement, id_fraction, id_class, id_manufacturer);


--
-- Name: idx_geo_ship_geom; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_ship_geom ON public.starship USING gist (geom);


--
-- Name: idx_geo_ship_geom_geometry; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_ship_geom_geometry ON public.starship USING gist (((geom)::public.geometry));


--
-- Name: idx_geo_trans_fk; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_trans_fk ON public.transport USING btree (id_settlement, id_class, manufacturer);


--
-- Name: idx_geo_trans_geom; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_trans_geom ON public.transport USING gist (geom);


--
-- Name: idx_geo_trans_geom_geometry; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_geo_trans_geom_geometry ON public.transport USING gist (((geom)::public.geometry));


--
-- Name: artifact fk_artifact_era; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.artifact
    ADD CONSTRAINT fk_artifact_era FOREIGN KEY (id_era) REFERENCES public.ers(id);


--
-- Name: artifact fk_artifact_settlement; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.artifact
    ADD CONSTRAINT fk_artifact_settlement FOREIGN KEY (id_settlement) REFERENCES public.settlement(id);


--
-- Name: artifact fk_artifact_type; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.artifact
    ADD CONSTRAINT fk_artifact_type FOREIGN KEY (id_type) REFERENCES public.artifact_type(id);


--
-- Name: character fk_character_class; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."character"
    ADD CONSTRAINT fk_character_class FOREIGN KEY (id_class) REFERENCES public.character_class(id);


--
-- Name: character fk_character_fraction; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."character"
    ADD CONSTRAINT fk_character_fraction FOREIGN KEY (id_fraction) REFERENCES public.fraction(id);


--
-- Name: character fk_character_kind; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."character"
    ADD CONSTRAINT fk_character_kind FOREIGN KEY (id_kind) REFERENCES public.kind(id);


--
-- Name: character fk_character_lightsaber_color; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."character"
    ADD CONSTRAINT fk_character_lightsaber_color FOREIGN KEY (id_lightsaber_color) REFERENCES public.lightsaber_color(id);


--
-- Name: character fk_character_settlement; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."character"
    ADD CONSTRAINT fk_character_settlement FOREIGN KEY (id_settlement) REFERENCES public.settlement(id);


--
-- Name: settlement fk_settlement_municipal_entity; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.settlement
    ADD CONSTRAINT fk_settlement_municipal_entity FOREIGN KEY (id_municipal_entity) REFERENCES public.municipal_entity(id);


--
-- Name: starship fk_starship_class; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.starship
    ADD CONSTRAINT fk_starship_class FOREIGN KEY (id_class) REFERENCES public.starship_class(id);


--
-- Name: starship fk_starship_fraction; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.starship
    ADD CONSTRAINT fk_starship_fraction FOREIGN KEY (id_fraction) REFERENCES public.fraction(id);


--
-- Name: starship fk_starship_manufacturer; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.starship
    ADD CONSTRAINT fk_starship_manufacturer FOREIGN KEY (id_manufacturer) REFERENCES public.manufacturer(id);


--
-- Name: starship fk_starship_settlement; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.starship
    ADD CONSTRAINT fk_starship_settlement FOREIGN KEY (id_settlement) REFERENCES public.settlement(id);


--
-- Name: transport fk_transport_class; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transport
    ADD CONSTRAINT fk_transport_class FOREIGN KEY (id_class) REFERENCES public.transport_class(id);


--
-- Name: transport fk_transport_manufacturer; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transport
    ADD CONSTRAINT fk_transport_manufacturer FOREIGN KEY (manufacturer) REFERENCES public.manufacturer(id);


--
-- Name: transport fk_transport_settlement; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transport
    ADD CONSTRAINT fk_transport_settlement FOREIGN KEY (id_settlement) REFERENCES public.settlement(id);


--
-- Name: weapon_character fk_weapon_character_character; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon_character
    ADD CONSTRAINT fk_weapon_character_character FOREIGN KEY (id_character) REFERENCES public."character"(id) ON DELETE CASCADE;


--
-- Name: weapon_character fk_weapon_character_weapon; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon_character
    ADD CONSTRAINT fk_weapon_character_weapon FOREIGN KEY (id_weapon) REFERENCES public.weapon(id) ON DELETE CASCADE;


--
-- Name: weapon_transport fk_weapon_transport_transport; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon_transport
    ADD CONSTRAINT fk_weapon_transport_transport FOREIGN KEY (id_transport) REFERENCES public.transport(id) ON DELETE CASCADE;


--
-- Name: weapon_transport fk_weapon_transport_weapon; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.weapon_transport
    ADD CONSTRAINT fk_weapon_transport_weapon FOREIGN KEY (id_weapon) REFERENCES public.weapon(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

