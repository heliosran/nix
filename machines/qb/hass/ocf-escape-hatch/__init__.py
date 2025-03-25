from homeassistant.helpers import entity_platform as ep
from pysmartthings import Capability, Command


async def async_setup(hass, _):
    async def do_ocf_post(call):
        entity_ids = call.data['entity_id']
        path = call.data['path']
        params = call.data['params']

        platforms = ep.async_get_platforms(hass, "smartthings")
        entities = []

        for platform in platforms:
            for entity_id in entity_ids:
                if entity := platform.entities.get(entity_id):
                    entities.append(entity)

        for entity in entities:
            if entity.supports_capability(Capability.EXECUTE):
                await entity.execute_device_command(
                    Capability.EXECUTE,
                    Command.EXECUTE,
                    argument=[path, params],
                )

    hass.services.async_register(
        "smartthings_ocf_escape_hatch",
        "ocf_post",
        do_ocf_post,
    )

    return True
