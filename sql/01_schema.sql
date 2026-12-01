-- sql/01_schema.sql
-- 영화 평점 서비스 운영 스키마 (MySQL 8.x / RDS movie_db)
-- 9주차까지의 엔티티(Member, Rating, Favorite)와 일치하도록 작성했습니다.
-- 서버는 ddl-auto: validate로 실행되므로, 이 스키마가 엔티티와 다르면 서버가 시작되지 않습니다.
--
-- 실행 예시 (EC2 안에서, 비밀번호는 프롬프트에 입력):
--   mysql -h {RDS_ENDPOINT} -P 3306 -u {DB_USER} -p movie_db < 01_schema.sql
--
-- 이미 테이블이 있으면 건너뛰도록 IF NOT EXISTS를 사용합니다. (데이터를 지우지 않습니다)

-- 회원 (entity/Member.java)
CREATE TABLE IF NOT EXISTS member (
    member_id   BIGINT       NOT NULL AUTO_INCREMENT,
    email       VARCHAR(254) NOT NULL,
    password    VARCHAR(60)  NOT NULL,              -- BCrypt 해시 길이(60자)
    nickname    VARCHAR(50)  NOT NULL,
    created_at  DATETIME(6)  NOT NULL,
    updated_at  DATETIME(6)  NOT NULL,
    PRIMARY KEY (member_id),
    CONSTRAINT uk_member_email    UNIQUE (email),
    CONSTRAINT uk_member_nickname UNIQUE (nickname)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 평점 (entity/Rating.java)
-- 한 회원은 한 영화에 평점을 하나만 남길 수 있습니다 → (member_id, movie_id) 유니크
CREATE TABLE IF NOT EXISTS rating (
    rating_id   BIGINT      NOT NULL AUTO_INCREMENT,
    member_id   BIGINT      NOT NULL,
    movie_id    BIGINT      NOT NULL,              -- TMDB 영화 ID (우리 DB의 외래 키 아님)
    score       TINYINT     NOT NULL,              -- 1~5 (검증은 애플리케이션에서)
    comment     TEXT        NULL,
    created_at  DATETIME(6) NOT NULL,
    updated_at  DATETIME(6) NOT NULL,
    PRIMARY KEY (rating_id),
    CONSTRAINT uk_rating_member_movie UNIQUE (member_id, movie_id),
    CONSTRAINT fk_rating_member FOREIGN KEY (member_id) REFERENCES member (member_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 즐겨찾기 (entity/Favorite.java)
-- 한 회원은 한 영화를 한 번만 즐겨찾기할 수 있습니다 → (member_id, movie_id) 유니크
CREATE TABLE IF NOT EXISTS favorite (
    favorite_id BIGINT      NOT NULL AUTO_INCREMENT,
    member_id   BIGINT      NOT NULL,
    movie_id    BIGINT      NOT NULL,              -- TMDB 영화 ID (우리 DB의 외래 키 아님)
    created_at  DATETIME(6) NOT NULL,
    updated_at  DATETIME(6) NOT NULL,
    PRIMARY KEY (favorite_id),
    CONSTRAINT uk_favorite_member_movie UNIQUE (member_id, movie_id),
    CONSTRAINT fk_favorite_member FOREIGN KEY (member_id) REFERENCES member (member_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 인덱스 참고
-- * member: email, nickname 유니크 인덱스 → 로그인(findByEmail), 중복 확인(existsBy...)에 사용
-- * rating / favorite: (member_id, movie_id) 유니크 인덱스 하나로
--     - 중복 확인 existsByMember_MemberIdAndMovieId (두 컬럼 모두 사용)
--     - 회원별 목록 findByMember_MemberIdOrderBy...Desc (앞 컬럼 member_id 사용)
--     - member_id 외래 키 인덱스
--   를 모두 처리하므로 별도 인덱스를 만들지 않습니다.
