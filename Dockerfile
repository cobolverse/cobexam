# The exam room: GnuCOBOL 3.2, rustc and Python. make grade runs it with no
# network, a read-only filesystem and an unprivileged user, because grading
# runs code that a model wrote.
FROM ubuntu:26.04
RUN apt-get update -qq \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
      gnucobol3 rustc python3
RUN useradd --create-home examinee
COPY cobexam /exam/cobexam
COPY programs /exam/programs
COPY honours /exam/honours
WORKDIR /exam
ENV COBEXAM_SANDBOX=1 PYTHONDONTWRITEBYTECODE=1
USER examinee
ENTRYPOINT ["python3", "-m", "cobexam"]
