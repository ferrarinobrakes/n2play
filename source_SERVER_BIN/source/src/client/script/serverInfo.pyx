# -*- coding: utf-8 -*-

import os.path


def Get():
    return {
        "Sasoria - Local": {
            "mark": 0,
            "auth": ("25.40.251.100", 11003),
            "channel": [
                ("25.40.251.100", 13010),
                ("25.40.251.100", 13020),
                ("25.40.251.100", 13030),
                ("25.40.251.100", 13040),
            ],
            "active": True,
        },
     #   "Sasori VPS": {
     #       "mark": 0,
     #       "auth": ("192.109.245.228", 11003),
     #       "channel": [
     #           ("192.109.245.228", 13010),
     #           ("192.109.245.228", 13020),
	 #
     #       ],
     #       "active": True,
     #   },
        "Dev": {
            "mark": 0,
            "auth": ("95.111.236.138", 11002),
            "channel": [
                ("95.111.236.138", 13010),
                ("95.111.236.138", 13020),
            ],
            "active": os.path.isfile("./na_dev")
        },

        "Sasori - WINDOWS": {
            "mark": 0,
            "auth": ("127.0.0.1", 11002),
            "channel": [
                ("127.0.0.1", 13010),
                ("127.0.0.1", 13020),
            ],
            #"active": os.path.isfile("./local_test")
			"active": True,
        },
    }
