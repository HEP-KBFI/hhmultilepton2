export cluster="manivald" # choices: "lxplus" or "manivald"

export MULTILEPTON_CONDOR_SPRACE="false"
export CF_CERN_USER="$USER"
export CF_CERN_USER_FIRSTCHAR="${CF_CERN_USER:0:1}"
export CF_DATA="$CF_REPO_BASE/columnflow_venv"
export CF_SOFTWARE_BASE="$CF_DATA/software"
export CF_VENV_BASE="$CF_SOFTWARE_BASE/venvs"
export CF_STORE_NAME="cf_store"
export CF_WLCG_USE_CACHE="true"
export CF_WLCG_CACHE_CLEANUP="false"
export CF_WLCG_CACHE_MAX_SIZE=15GB
export CF_WLCG_CACHE_GLOBAL_LOCK="true"
export CF_VENV_SETUP_MODE_UPDATE="false"
export CF_VENV_SETUP_MODE="update"
export CF_INTERACTIVE_VENV_FILE=""
export CF_LOCAL_SCHEDULER="true"
export CF_SCHEDULER_HOST="127.0.0.1"
export CF_SCHEDULER_PORT="8082"
export CF_FLAVOR="cms"
export LAW_CMS_VO="cms"
export WLCG_REMOTE_SETUP_FORCE="false"

if [ "$cluster" = "manivald" ]; then
    export OPENBLAS_NUM_THREADS=2
    export WLCG_FILE_SYSTEM="wlcg_fs_manivald"
    export MULTILEPTON_LFN_SOURCES="wlcg_fs_global_redirector, wlcg_fs_infn_redirector, wlcg_fs_desy_store"
    export MULTILEPTON_WLCG_RETRIES="3"
    export MULTILEPTON_WLCG_RETRY_DELAY="30s"
    # luigi forks the task process after the parent already used XrdCl (store stat in complete()).
    # With setup.sh default XRD_RUNFORKHANDLER=0 the forked child deadlocks forever in
    # XrdCl::FileSystem::Stat, so slurm jobs freeze right after "running cf.X(branch=N)".
    # =1 re-inits XrdCl in the child (verified: 1-branch CalibrateEvents job completes in 3 min).
    # Exported here so sbatch forwards it into the jobs (setup.sh only defaults it via ":-0").
    export XRD_RUNFORKHANDLER="1"
    export CF_CRAB_STORAGE_ELEMENT="T2_EE_Estonia"
    export CF_CRAB_SANDBOX_NAME="CMSSW_10_6_18::arch=slc7_amd64_gcc700"
    export CF_SLURM_FLAVOR="manivald"
    export CF_SLURM_PARTITION="main"
    export CF_SLURM_CPUS=4
    export CF_SLURM_RUNTIME=6h
    export CF_SLURM_MEM_PER_CPU=4GB
    export CF_CLUSTER_LOCAL_PATH="/local/$CF_CERN_USER/HHMultilepton_Run3/"
    export CF_WLCG_CACHE_ROOT="$CF_CLUSTER_LOCAL_PATH/cf_scratch"
    export TMPDIR="/scratch/local/$CF_CERN_USER"

elif [ "$cluster" = "lxplus" ]; then
    export CF_CRAB_SANDBOX_NAME="CMSSW_14_2_1::arch=el9_amd64_gcc21"
    export CF_HTCONDOR_FLAVOR="cern_el9"   # or "cern" for older versions of lxplus not using ELMA9
    export CF_HTCONDOR_MEMORY=2GB
    export CF_HTCONDOR_DISK=5GB
    export CF_HTCONDOR_RUNTIME=3h
    export CF_SLURM_RUNTIME=6h
    export TMPDIR="/tmp/$CF_CERN_USER"

    if [ "$MULTILEPTON_CONDOR_SPRACE" = "true" ]; then
        export MULTILEPTON_LFN_SOURCES="wlcg_fs_global_redirector, wlcg_fs_infn_redirector, wlcg_fs_desy_store"
        export MULTILEPTON_WLCG_RETRIES="3"
        export MULTILEPTON_WLCG_RETRY_DELAY="30s"
        export MULTILEPTON_RES_CALIBRATE="htcondor_memory=8.00GB, crab_memory=8000MB"
        export MULTILEPTON_RES_SELECT="htcondor_memory=6.25GB, crab_memory=5000MB"
        export MULTILEPTON_RES_PRODUCE="htcondor_memory=3.00GB, crab_memory=3000MB"
        export MULTILEPTON_TRIGGER_SF_BASE="$MULTILEPTON_BASE/multilepton/data/TriggerScaleFactors"
        export WLCG_FILE_SYSTEM="wlcg_fs_sprace"
        export MULTILEPTON_REDUCED_BASE_FS="wlcg, wlcg_fs_sprace_webdav"
        export WLCG_REMOTE_SETUP_FORCE="true"
        export CF_CRAB_STORAGE_ELEMENT="T2_BR_SPRACE"
        export CF_HTCONDOR_LOGS=false
        export CF_CLUSTER_LOCAL_PATH="/afs/cern.ch/user/$CF_CERN_USER_FIRSTCHAR/$CF_CERN_USER/HHMultilepton_Run3"  # work area on AFS while the clone itself lives on EOS
        export CF_WLCG_CACHE_ROOT="$TMPDIR/cf_wlcg_cache"  # Keep the wlcg cache out of AFS
    else
        export WLCG_FILE_SYSTEM="wlcg_fs_cernbox"
        export CF_CRAB_STORAGE_ELEMENT="T2_CH_CERN"
        export CF_HTCONDOR_LOGS=true
        export CF_CLUSTER_LOCAL_PATH="/eos/user/$CF_CERN_USER_FIRSTCHAR/$CF_CERN_USER/HHMultilepton_Run3/"
        export CF_WLCG_CACHE_ROOT="$CF_CLUSTER_LOCAL_PATH/cf_scratch"
        # export CF_OUTPUT_BASE_FS="local, local_eos_user"
    fi
fi

export CF_CRAB_BASE_DIRECTORY="/store/user/$CF_CERN_USER/HHMultilepton_Run3/cf_crab_outputs"
export CF_STORE_LOCAL="$CF_CLUSTER_LOCAL_PATH/$CF_STORE_NAME"
export CF_JOB_BASE="$CF_CLUSTER_LOCAL_PATH/cf_jobs"

