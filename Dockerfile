ARG IMAGE=quay.io/jupyter/minimal-notebook:hub-5.4.3
FROM $IMAGE

USER root

# Install any extra packages
RUN apt-get update --yes && \
    apt-get install --yes --no-install-recommends \
    build-essential \
    rclone && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Switch back to jovyan to avoid accidental container runs as root
USER ${NB_UID}

# Install Python 3 packages
RUN mamba install --yes \
    's3contents' \
    'hybridcontents' \
    'nodejs>=20.19' && \
    printf '%s\n' \
           "" \
           "c.ResourceUseDisplay.track_cpu_percent = True" \
           "c.ResourceUseDisplay.track_disk_usage = True" \
           "c.ResourceUseDisplay.mem_warning_threshold = 0.1" \
           "c.ResourceUseDisplay.enable_prometheus_metrics = False" \
           >> /etc/jupyter/jupyter_notebook_config.py && \
    mamba clean --all -f -y && \
    fix-permissions "${CONDA_DIR}" && \
    fix-permissions "/home/${NB_USER}"

# Install our theme and any other useful extensions
RUN pip install git+https://github.com/andybotting/nectar_jupyterlab_theme.git && \
    pip install jupyter-resource-usage jupyterlab-logout

# Install our customisations to the frontend
COPY overrides.json /tmp
RUN mkdir -p ${CONDA_DIR}/share/jupyter/lab/settings && \
    cp /tmp/overrides.json ${CONDA_DIR}/share/jupyter/lab/settings/overrides.json

ENV PATH="${HOME}/.local/bin:${PATH}" \
    PIP_USER=1
