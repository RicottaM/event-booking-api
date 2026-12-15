import { Injectable, NotFoundException } from '@nestjs/common';
import { CreateEventDto } from './dto/create-event.dto.js';
import { UpdateEventDto } from './dto/update-event.dto.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { ListEventsQueryDto } from './dto/list-events-query.dto.js';
import { EventStatus } from '../generated/prisma/enums.js';

@Injectable()
export class EventsService {
  constructor(private readonly prisma: PrismaService) {}

  create(createEventDto: CreateEventDto) {
    return 'This action adds a new event';
  }

  async findAll(query: ListEventsQueryDto) {
    const where = { status: EventStatus.PUBLISHED };

    const [events, total] = await Promise.all([
      this.prisma.event.findMany({
        where,
        orderBy: [{ startsAt: 'asc' }, { id: 'asc' }],
        take: query.limit,
        skip: query.offset,
      }),
      this.prisma.event.count({ where }),
    ]);

    return {
      events,
      total,
      limit: query.limit,
      offset: query.offset,
    };
  }

  async findOne(id: string) {
    const event = await this.prisma.event.findUnique({
      where: {
        id,
        status: EventStatus.PUBLISHED,
      },
    });

    if (!event) {
      throw new NotFoundException('Event not found');
    }

    return event;
  }

  update(id: number, updateEventDto: UpdateEventDto) {
    return `This action updates a #${id} event`;
  }

  remove(id: string) {
    return `This action removes a #${id} event`;
  }
}
