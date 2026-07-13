FROM python:3.11-slim

# Create a non-root user
RUN useradd -m -u 1000 user

USER user
ENV HOME=/home/user \
    PATH=/home/user/.local/bin:$PATH

WORKDIR $HOME/app

COPY --chown=user . $HOME/app

# Ensure default directories exist and are writable
RUN mkdir -p $HOME/app/uploads $HOME/app/data/chromadb && \
    chmod -R 777 $HOME/app/uploads $HOME/app/data

RUN pip install --no-cache-dir -r requirements.txt

# Expose the HF space port
EXPOSE 7860

# Run with Gunicorn
CMD ["gunicorn", "-w", "2", "--threads", "4", "--timeout", "120", "-b", "0.0.0.0:7860", "app:app"]
