
import json

from kafka import KafkaConsumer

from bluesky_adaptive.server import (
    register_variable,
    shutdown_decorator,
    startup_decorator,
)

"""
 For this initial test, this builds a per-event agent
 that suggests either -1 or 1 based on the most recent data. 
 Since our detector is random, we will move to -1 if the most 
 recent detector signal was less than 0.5, and to 1 otherwise.
"""
class Agent:
    def __init__(self):
        self.last_value = None
    
    def ingest(self, x, y):
        self.last_value = y


    def ingest_many(self, xs, ys):
        for x, y in zip(xs, ys):
            self.ingest(x, y)

    def suggest(self, batch_size=1):
        if self.last_value is None:
            return 0
        return [-1] if self.last_value < 0.5 else [1]

# Required codeo for agents, from bluesky-pods adaptive agents
@startup_decorator
def startup():
    agent.start()


@shutdown_decorator
def shutdown_agent():
    return agent.stop()


agent = Agent()
