FROM public.ecr.aws/amazonlinux/amazonlinux:2023-minimal
RUN curl -fsSL -o /tmp/emulator.rpm https://downloads.aws.com/aws-emulator/packages/aws-emulator/LTS/latest/aws-emulator-aarch64.rpm
RUN rpm -K --nosignature /tmp/emulator.rpm && rpm -i --nosignature /tmp/emulator.rpm && rm /tmp/emulator.rpm
ENTRYPOINT ["aws-emulator", "-b", "0.0.0.0"]
