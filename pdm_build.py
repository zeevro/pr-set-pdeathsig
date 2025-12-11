from __future__ import annotations

import pathlib
import shlex
import subprocess
import sysconfig
from typing import TYPE_CHECKING

from pdm.backend._vendor.packaging import tags

if TYPE_CHECKING:
    from pdm.backend.hooks import Context


def pdm_build_hook_enabled(context: Context) -> bool:
    return context.target != 'sdist'


def pdm_build_initialize(context: Context) -> None:
    context.config_settings['--plat-name'] = next(tags.sys_tags()).platform
    subprocess.check_call([
        *shlex.split(sysconfig.get_config_var('CC')),
        '-o',
        pathlib.Path(context.ensure_build_dir(), 'pr-set-pdeathsig'),
        'pr-set-pdeathsig.c',
    ])
