FROM ubuntu:24.04 as build

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update -y && apt-get upgrade -y
RUN apt-get install --no-install-recommends -y python3.9 python3.9-dev python3.9-venv python3-pip python3-wheel build-essential 
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

RUN python3.9 -m venv /home/s3tester/venv
ENV PATH="/home/s3tester/venv/bin:$PATH"

COPY requirements.txt .
RUN pip3 install --no-cache-dir wheel
RUN pip3 install --no-cache-dir -r requirements.txt

FROM ubuntu:24.04 AS runner
RUN apt-get update -y && apt-get upgrade -y
RUN apt-get install --no-install-recommends -y python3.9 python3.9-venv
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home s3tester
COPY --from=build /home/s3tester/venv /home/s3tester/venv

USER s3tester
RUN mkdir /home/s3tester/s3-tests
WORKDIR /home/s3tester/s3-tests
COPY . .

ENV PYTHONUNBUFFERED=1

ENV VIRTUAL_ENV=/home/s3tester/venv
ENV PATH="/home/s3tester/venv/bin:$PATH"
ENV S3TEST_CONF="/home/s3tester/s3-tests/s3test.conf"
ENV S3TEST_PATH=""

ENTRYPOINT ["/home/s3tester/s3-tests/entrypoint.sh"]
