from setuptools import setup, find_packages

setup(
    name="concert_ua_backend",
    version="1.0.0",
    packages=find_packages(),
    include_package_data=True,
    install_requires=[
        "Flask>=3.0.0",
        "Flask-SQLAlchemy>=3.1.1",
        "PyMySQL>=1.1.0",
        "PyYAML>=6.0.1",
    ],
    entry_points={
        "console_scripts": [
            "concert-backend=app:main",
        ],
    },
)
