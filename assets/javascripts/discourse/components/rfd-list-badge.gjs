import RfdStateBadge from "./rfd-state-badge.gjs";

<template>
  {{#if @outletArgs.topic.rfd_label}}
    <RfdStateBadge
      @label={{@outletArgs.topic.rfd_label}}
      @state={{@outletArgs.topic.rfd_state}}
    />
  {{/if}}
</template>
