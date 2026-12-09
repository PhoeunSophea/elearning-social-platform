--
-- PostgreSQL database dump
--

\restrict OePgHBjh2sc9qz6dG9ahEKfWIrbhbhygdYe6MmTMgryUZkyFilixuVNRmaVSetF

-- Dumped from database version 15.18 (Homebrew)
-- Dumped by pg_dump version 15.18 (Homebrew)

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: tbl_article_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_article_categories (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: tbl_article_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_article_categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_article_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_article_categories_id_seq OWNED BY public.tbl_article_categories.id;


--
-- Name: tbl_article_saves; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_article_saves (
    id integer NOT NULL,
    user_id integer NOT NULL,
    article_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: tbl_article_saves_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_article_saves_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_article_saves_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_article_saves_id_seq OWNED BY public.tbl_article_saves.id;


--
-- Name: tbl_articles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_articles (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    description character varying(500),
    content text NOT NULL,
    cover_image character varying(255),
    category_id integer,
    tags jsonb DEFAULT '[]'::jsonb,
    author_id integer NOT NULL,
    view_count integer DEFAULT 0,
    like_count integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone,
    deleted_at timestamp without time zone
);


--
-- Name: tbl_articles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_articles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_articles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_articles_id_seq OWNED BY public.tbl_articles.id;


--
-- Name: tbl_comments_reactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_comments_reactions (
    id integer NOT NULL,
    comment_id integer NOT NULL,
    user_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: tbl_comments_reactions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_comments_reactions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_comments_reactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_comments_reactions_id_seq OWNED BY public.tbl_comments_reactions.id;


--
-- Name: tbl_follows; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_follows (
    id bigint NOT NULL,
    follower_id integer NOT NULL,
    following_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: tbl_follows_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_follows_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_follows_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_follows_id_seq OWNED BY public.tbl_follows.id;


--
-- Name: tbl_notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_notifications (
    id integer NOT NULL,
    user_id integer NOT NULL,
    actor_id integer NOT NULL,
    type character varying(20) NOT NULL,
    post_id integer,
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: tbl_notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_notifications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_notifications_id_seq OWNED BY public.tbl_notifications.id;


--
-- Name: tbl_post_images; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_post_images (
    id bigint NOT NULL,
    post_id bigint NOT NULL,
    image_url text NOT NULL,
    "position" integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: tbl_post_images_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_post_images_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_post_images_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_post_images_id_seq OWNED BY public.tbl_post_images.id;


--
-- Name: tbl_post_saves; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_post_saves (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    post_id bigint NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: tbl_post_saves_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_post_saves_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_post_saves_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_post_saves_id_seq OWNED BY public.tbl_post_saves.id;


--
-- Name: tbl_post_stickers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_post_stickers (
    id integer NOT NULL,
    post_id integer NOT NULL,
    sticker_id character varying(50) NOT NULL,
    "position" integer DEFAULT 0 NOT NULL
);


--
-- Name: tbl_post_stickers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_post_stickers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_post_stickers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_post_stickers_id_seq OWNED BY public.tbl_post_stickers.id;


--
-- Name: tbl_posts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_posts (
    id bigint NOT NULL,
    user_id integer NOT NULL,
    content text,
    view_count integer DEFAULT 0,
    status_id smallint,
    "order" integer,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_by integer,
    updated_at timestamp without time zone,
    deleted_by integer,
    deleted_at timestamp without time zone,
    shared_post_id integer,
    share_count integer DEFAULT 0,
    video_url text,
    shared_quote_id integer,
    shared_article_id integer
);


--
-- Name: tbl_posts_comments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_posts_comments (
    id bigint NOT NULL,
    post_id integer NOT NULL,
    user_id integer NOT NULL,
    parent_id integer,
    content text NOT NULL,
    status_id smallint,
    "order" integer,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_by integer,
    updated_at timestamp without time zone,
    deleted_by integer,
    deleted_at timestamp without time zone
);


--
-- Name: tbl_posts_comments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_posts_comments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_posts_comments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_posts_comments_id_seq OWNED BY public.tbl_posts_comments.id;


--
-- Name: tbl_posts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_posts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_posts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_posts_id_seq OWNED BY public.tbl_posts.id;


--
-- Name: tbl_posts_reactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_posts_reactions (
    id bigint NOT NULL,
    post_id integer NOT NULL,
    user_id integer NOT NULL,
    reaction_type character varying(20) DEFAULT 'like'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: tbl_posts_reactions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_posts_reactions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_posts_reactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_posts_reactions_id_seq OWNED BY public.tbl_posts_reactions.id;


--
-- Name: tbl_quote_reactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_quote_reactions (
    id integer NOT NULL,
    quote_id integer NOT NULL,
    user_id integer NOT NULL,
    reaction_type character varying(20) DEFAULT 'like'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: tbl_quote_reactions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_quote_reactions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_quote_reactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_quote_reactions_id_seq OWNED BY public.tbl_quote_reactions.id;


--
-- Name: tbl_quotes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_quotes (
    id integer NOT NULL,
    user_id integer NOT NULL,
    title character varying(255) NOT NULL,
    content text NOT NULL,
    category character varying(50) DEFAULT 'Motivation'::character varying,
    visibility character varying(10) DEFAULT 'public'::character varying,
    view_count integer DEFAULT 0,
    share_count integer DEFAULT 0,
    created_by integer,
    created_at timestamp without time zone DEFAULT now(),
    updated_by integer,
    updated_at timestamp without time zone,
    deleted_by integer,
    deleted_at timestamp without time zone
);


--
-- Name: tbl_quotes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_quotes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_quotes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_quotes_id_seq OWNED BY public.tbl_quotes.id;


--
-- Name: tbl_song_likes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_song_likes (
    song_id integer NOT NULL,
    user_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: tbl_song_play_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_song_play_history (
    id integer NOT NULL,
    user_id integer NOT NULL,
    song_id integer NOT NULL,
    played_at timestamp without time zone DEFAULT now()
);


--
-- Name: tbl_song_play_history_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_song_play_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_song_play_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_song_play_history_id_seq OWNED BY public.tbl_song_play_history.id;


--
-- Name: tbl_songs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_songs (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    artist character varying(255) NOT NULL,
    audio_url text NOT NULL,
    cover_url text,
    duration_seconds integer DEFAULT 0,
    category character varying(100),
    play_count integer DEFAULT 0,
    created_by integer,
    created_at timestamp without time zone DEFAULT now(),
    updated_by integer,
    updated_at timestamp without time zone,
    deleted_by integer,
    deleted_at timestamp without time zone
);


--
-- Name: tbl_songs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_songs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_songs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_songs_id_seq OWNED BY public.tbl_songs.id;


--
-- Name: tbl_stories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_stories (
    id bigint NOT NULL,
    user_id integer NOT NULL,
    image_url character varying(255) NOT NULL,
    expires_at timestamp without time zone DEFAULT (now() + '24:00:00'::interval),
    status_id smallint,
    "order" integer,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_by integer,
    updated_at timestamp without time zone,
    deleted_by integer,
    deleted_at timestamp without time zone,
    media_type character varying(10) DEFAULT 'image'::character varying
);


--
-- Name: tbl_stories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_stories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_stories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_stories_id_seq OWNED BY public.tbl_stories.id;


--
-- Name: tbl_story_reactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_story_reactions (
    id integer NOT NULL,
    story_id integer NOT NULL,
    user_id integer NOT NULL,
    type character varying(10) NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT tbl_story_reactions_type_check CHECK (((type)::text = ANY ((ARRAY['like'::character varying, 'save'::character varying])::text[])))
);


--
-- Name: tbl_story_reactions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_story_reactions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_story_reactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_story_reactions_id_seq OWNED BY public.tbl_story_reactions.id;


--
-- Name: tbl_users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tbl_users (
    id bigint NOT NULL,
    first_name character varying(30) DEFAULT NULL::character varying,
    last_name character varying(30) DEFAULT NULL::character varying,
    user_name character varying(82) NOT NULL,
    email character varying(50) DEFAULT NULL::character varying,
    password character varying(255) NOT NULL,
    role_name character varying(20) NOT NULL,
    role_id integer NOT NULL,
    is_admin boolean DEFAULT false,
    login_session text,
    last_login timestamp without time zone,
    currency_id integer,
    language_id integer,
    status_id smallint,
    "order" integer,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_by integer,
    updated_at timestamp without time zone,
    deleted_by integer,
    deleted_at timestamp without time zone,
    avatar_url character varying(255) DEFAULT NULL::character varying,
    bio text,
    location character varying(255),
    cover_url text
);


--
-- Name: tbl_users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tbl_users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tbl_users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tbl_users_id_seq OWNED BY public.tbl_users.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    username character varying(50),
    password character varying(100)
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: tbl_article_categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_article_categories ALTER COLUMN id SET DEFAULT nextval('public.tbl_article_categories_id_seq'::regclass);


--
-- Name: tbl_article_saves id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_article_saves ALTER COLUMN id SET DEFAULT nextval('public.tbl_article_saves_id_seq'::regclass);


--
-- Name: tbl_articles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_articles ALTER COLUMN id SET DEFAULT nextval('public.tbl_articles_id_seq'::regclass);


--
-- Name: tbl_comments_reactions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_comments_reactions ALTER COLUMN id SET DEFAULT nextval('public.tbl_comments_reactions_id_seq'::regclass);


--
-- Name: tbl_follows id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_follows ALTER COLUMN id SET DEFAULT nextval('public.tbl_follows_id_seq'::regclass);


--
-- Name: tbl_notifications id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_notifications ALTER COLUMN id SET DEFAULT nextval('public.tbl_notifications_id_seq'::regclass);


--
-- Name: tbl_post_images id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_images ALTER COLUMN id SET DEFAULT nextval('public.tbl_post_images_id_seq'::regclass);


--
-- Name: tbl_post_saves id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_saves ALTER COLUMN id SET DEFAULT nextval('public.tbl_post_saves_id_seq'::regclass);


--
-- Name: tbl_post_stickers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_stickers ALTER COLUMN id SET DEFAULT nextval('public.tbl_post_stickers_id_seq'::regclass);


--
-- Name: tbl_posts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts ALTER COLUMN id SET DEFAULT nextval('public.tbl_posts_id_seq'::regclass);


--
-- Name: tbl_posts_comments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts_comments ALTER COLUMN id SET DEFAULT nextval('public.tbl_posts_comments_id_seq'::regclass);


--
-- Name: tbl_posts_reactions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts_reactions ALTER COLUMN id SET DEFAULT nextval('public.tbl_posts_reactions_id_seq'::regclass);


--
-- Name: tbl_quote_reactions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_quote_reactions ALTER COLUMN id SET DEFAULT nextval('public.tbl_quote_reactions_id_seq'::regclass);


--
-- Name: tbl_quotes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_quotes ALTER COLUMN id SET DEFAULT nextval('public.tbl_quotes_id_seq'::regclass);


--
-- Name: tbl_song_play_history id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_song_play_history ALTER COLUMN id SET DEFAULT nextval('public.tbl_song_play_history_id_seq'::regclass);


--
-- Name: tbl_songs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_songs ALTER COLUMN id SET DEFAULT nextval('public.tbl_songs_id_seq'::regclass);


--
-- Name: tbl_stories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_stories ALTER COLUMN id SET DEFAULT nextval('public.tbl_stories_id_seq'::regclass);


--
-- Name: tbl_story_reactions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_story_reactions ALTER COLUMN id SET DEFAULT nextval('public.tbl_story_reactions_id_seq'::regclass);


--
-- Name: tbl_users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_users ALTER COLUMN id SET DEFAULT nextval('public.tbl_users_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: tbl_article_categories tbl_article_categories_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_article_categories
    ADD CONSTRAINT tbl_article_categories_name_key UNIQUE (name);


--
-- Name: tbl_article_categories tbl_article_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_article_categories
    ADD CONSTRAINT tbl_article_categories_pkey PRIMARY KEY (id);


--
-- Name: tbl_article_saves tbl_article_saves_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_article_saves
    ADD CONSTRAINT tbl_article_saves_pkey PRIMARY KEY (id);


--
-- Name: tbl_article_saves tbl_article_saves_user_id_article_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_article_saves
    ADD CONSTRAINT tbl_article_saves_user_id_article_id_key UNIQUE (user_id, article_id);


--
-- Name: tbl_articles tbl_articles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_articles
    ADD CONSTRAINT tbl_articles_pkey PRIMARY KEY (id);


--
-- Name: tbl_comments_reactions tbl_comments_reactions_comment_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_comments_reactions
    ADD CONSTRAINT tbl_comments_reactions_comment_id_user_id_key UNIQUE (comment_id, user_id);


--
-- Name: tbl_comments_reactions tbl_comments_reactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_comments_reactions
    ADD CONSTRAINT tbl_comments_reactions_pkey PRIMARY KEY (id);


--
-- Name: tbl_follows tbl_follows_follower_id_following_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_follows
    ADD CONSTRAINT tbl_follows_follower_id_following_id_key UNIQUE (follower_id, following_id);


--
-- Name: tbl_follows tbl_follows_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_follows
    ADD CONSTRAINT tbl_follows_pkey PRIMARY KEY (id);


--
-- Name: tbl_notifications tbl_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_notifications
    ADD CONSTRAINT tbl_notifications_pkey PRIMARY KEY (id);


--
-- Name: tbl_post_images tbl_post_images_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_images
    ADD CONSTRAINT tbl_post_images_pkey PRIMARY KEY (id);


--
-- Name: tbl_post_saves tbl_post_saves_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_saves
    ADD CONSTRAINT tbl_post_saves_pkey PRIMARY KEY (id);


--
-- Name: tbl_post_saves tbl_post_saves_user_id_post_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_saves
    ADD CONSTRAINT tbl_post_saves_user_id_post_id_key UNIQUE (user_id, post_id);


--
-- Name: tbl_post_stickers tbl_post_stickers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_stickers
    ADD CONSTRAINT tbl_post_stickers_pkey PRIMARY KEY (id);


--
-- Name: tbl_posts_comments tbl_posts_comments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts_comments
    ADD CONSTRAINT tbl_posts_comments_pkey PRIMARY KEY (id);


--
-- Name: tbl_posts tbl_posts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts
    ADD CONSTRAINT tbl_posts_pkey PRIMARY KEY (id);


--
-- Name: tbl_posts_reactions tbl_posts_reactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts_reactions
    ADD CONSTRAINT tbl_posts_reactions_pkey PRIMARY KEY (id);


--
-- Name: tbl_posts_reactions tbl_posts_reactions_post_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts_reactions
    ADD CONSTRAINT tbl_posts_reactions_post_id_user_id_key UNIQUE (post_id, user_id);


--
-- Name: tbl_quote_reactions tbl_quote_reactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_quote_reactions
    ADD CONSTRAINT tbl_quote_reactions_pkey PRIMARY KEY (id);


--
-- Name: tbl_quote_reactions tbl_quote_reactions_quote_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_quote_reactions
    ADD CONSTRAINT tbl_quote_reactions_quote_id_user_id_key UNIQUE (quote_id, user_id);


--
-- Name: tbl_quotes tbl_quotes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_quotes
    ADD CONSTRAINT tbl_quotes_pkey PRIMARY KEY (id);


--
-- Name: tbl_song_likes tbl_song_likes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_song_likes
    ADD CONSTRAINT tbl_song_likes_pkey PRIMARY KEY (song_id, user_id);


--
-- Name: tbl_song_play_history tbl_song_play_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_song_play_history
    ADD CONSTRAINT tbl_song_play_history_pkey PRIMARY KEY (id);


--
-- Name: tbl_song_play_history tbl_song_play_history_user_id_song_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_song_play_history
    ADD CONSTRAINT tbl_song_play_history_user_id_song_id_key UNIQUE (user_id, song_id);


--
-- Name: tbl_songs tbl_songs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_songs
    ADD CONSTRAINT tbl_songs_pkey PRIMARY KEY (id);


--
-- Name: tbl_stories tbl_stories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_stories
    ADD CONSTRAINT tbl_stories_pkey PRIMARY KEY (id);


--
-- Name: tbl_story_reactions tbl_story_reactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_story_reactions
    ADD CONSTRAINT tbl_story_reactions_pkey PRIMARY KEY (id);


--
-- Name: tbl_story_reactions tbl_story_reactions_story_id_user_id_type_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_story_reactions
    ADD CONSTRAINT tbl_story_reactions_story_id_user_id_type_key UNIQUE (story_id, user_id, type);


--
-- Name: tbl_users tbl_users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_users
    ADD CONSTRAINT tbl_users_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_comments_reactions_comment_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_comments_reactions_comment_id ON public.tbl_comments_reactions USING btree (comment_id);


--
-- Name: idx_notifications_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_user_id ON public.tbl_notifications USING btree (user_id);


--
-- Name: idx_notifications_user_unread; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_user_unread ON public.tbl_notifications USING btree (user_id, is_read);


--
-- Name: idx_post_stickers_post_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_post_stickers_post_id ON public.tbl_post_stickers USING btree (post_id);


--
-- Name: idx_quotes_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_quotes_category ON public.tbl_quotes USING btree (category);


--
-- Name: idx_quotes_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_quotes_created_at ON public.tbl_quotes USING btree (created_at DESC);


--
-- Name: idx_story_reactions_story; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_story_reactions_story ON public.tbl_story_reactions USING btree (story_id);


--
-- Name: idx_story_reactions_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_story_reactions_user ON public.tbl_story_reactions USING btree (user_id);


--
-- Name: tbl_posts fk_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts
    ADD CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_article_saves tbl_article_saves_article_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_article_saves
    ADD CONSTRAINT tbl_article_saves_article_id_fkey FOREIGN KEY (article_id) REFERENCES public.tbl_articles(id);


--
-- Name: tbl_article_saves tbl_article_saves_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_article_saves
    ADD CONSTRAINT tbl_article_saves_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_articles tbl_articles_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_articles
    ADD CONSTRAINT tbl_articles_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_articles tbl_articles_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_articles
    ADD CONSTRAINT tbl_articles_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.tbl_article_categories(id);


--
-- Name: tbl_comments_reactions tbl_comments_reactions_comment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_comments_reactions
    ADD CONSTRAINT tbl_comments_reactions_comment_id_fkey FOREIGN KEY (comment_id) REFERENCES public.tbl_posts_comments(id) ON DELETE CASCADE;


--
-- Name: tbl_comments_reactions tbl_comments_reactions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_comments_reactions
    ADD CONSTRAINT tbl_comments_reactions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id) ON DELETE CASCADE;


--
-- Name: tbl_follows tbl_follows_follower_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_follows
    ADD CONSTRAINT tbl_follows_follower_id_fkey FOREIGN KEY (follower_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_follows tbl_follows_following_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_follows
    ADD CONSTRAINT tbl_follows_following_id_fkey FOREIGN KEY (following_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_notifications tbl_notifications_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_notifications
    ADD CONSTRAINT tbl_notifications_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_notifications tbl_notifications_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_notifications
    ADD CONSTRAINT tbl_notifications_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.tbl_posts(id) ON DELETE CASCADE;


--
-- Name: tbl_notifications tbl_notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_notifications
    ADD CONSTRAINT tbl_notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_post_images tbl_post_images_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_images
    ADD CONSTRAINT tbl_post_images_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.tbl_posts(id) ON DELETE CASCADE;


--
-- Name: tbl_post_saves tbl_post_saves_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_saves
    ADD CONSTRAINT tbl_post_saves_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.tbl_posts(id) ON DELETE CASCADE;


--
-- Name: tbl_post_saves tbl_post_saves_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_saves
    ADD CONSTRAINT tbl_post_saves_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id) ON DELETE CASCADE;


--
-- Name: tbl_post_stickers tbl_post_stickers_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_post_stickers
    ADD CONSTRAINT tbl_post_stickers_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.tbl_posts(id) ON DELETE CASCADE;


--
-- Name: tbl_posts_comments tbl_posts_comments_parent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts_comments
    ADD CONSTRAINT tbl_posts_comments_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.tbl_posts_comments(id);


--
-- Name: tbl_posts_comments tbl_posts_comments_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts_comments
    ADD CONSTRAINT tbl_posts_comments_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.tbl_posts(id);


--
-- Name: tbl_posts_comments tbl_posts_comments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts_comments
    ADD CONSTRAINT tbl_posts_comments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_posts_reactions tbl_posts_reactions_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts_reactions
    ADD CONSTRAINT tbl_posts_reactions_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.tbl_posts(id);


--
-- Name: tbl_posts_reactions tbl_posts_reactions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts_reactions
    ADD CONSTRAINT tbl_posts_reactions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_posts tbl_posts_shared_article_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts
    ADD CONSTRAINT tbl_posts_shared_article_id_fkey FOREIGN KEY (shared_article_id) REFERENCES public.tbl_articles(id) ON DELETE SET NULL;


--
-- Name: tbl_posts tbl_posts_shared_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts
    ADD CONSTRAINT tbl_posts_shared_post_id_fkey FOREIGN KEY (shared_post_id) REFERENCES public.tbl_posts(id);


--
-- Name: tbl_posts tbl_posts_shared_quote_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_posts
    ADD CONSTRAINT tbl_posts_shared_quote_id_fkey FOREIGN KEY (shared_quote_id) REFERENCES public.tbl_quotes(id) ON DELETE SET NULL;


--
-- Name: tbl_quote_reactions tbl_quote_reactions_quote_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_quote_reactions
    ADD CONSTRAINT tbl_quote_reactions_quote_id_fkey FOREIGN KEY (quote_id) REFERENCES public.tbl_quotes(id);


--
-- Name: tbl_quote_reactions tbl_quote_reactions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_quote_reactions
    ADD CONSTRAINT tbl_quote_reactions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_quotes tbl_quotes_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_quotes
    ADD CONSTRAINT tbl_quotes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_song_likes tbl_song_likes_song_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_song_likes
    ADD CONSTRAINT tbl_song_likes_song_id_fkey FOREIGN KEY (song_id) REFERENCES public.tbl_songs(id);


--
-- Name: tbl_song_likes tbl_song_likes_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_song_likes
    ADD CONSTRAINT tbl_song_likes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_song_play_history tbl_song_play_history_song_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_song_play_history
    ADD CONSTRAINT tbl_song_play_history_song_id_fkey FOREIGN KEY (song_id) REFERENCES public.tbl_songs(id);


--
-- Name: tbl_stories tbl_stories_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_stories
    ADD CONSTRAINT tbl_stories_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id);


--
-- Name: tbl_story_reactions tbl_story_reactions_story_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_story_reactions
    ADD CONSTRAINT tbl_story_reactions_story_id_fkey FOREIGN KEY (story_id) REFERENCES public.tbl_stories(id) ON DELETE CASCADE;


--
-- Name: tbl_story_reactions tbl_story_reactions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tbl_story_reactions
    ADD CONSTRAINT tbl_story_reactions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.tbl_users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict OePgHBjh2sc9qz6dG9ahEKfWIrbhbhygdYe6MmTMgryUZkyFilixuVNRmaVSetF

