/* VSA32 移植适配：运行库没有 getchar，直接轮询 UART16550 接收寄存器。
 * RBR=0x10000000（读数据），LSR=0x10000005（bit0=DR 有数据）。 */
static int vsa_getchar(void) {
    volatile unsigned char *lsr = (volatile unsigned char *)0x10000005;
    volatile unsigned char *rbr = (volatile unsigned char *)0x10000000;
    while (!(*lsr & 1u)) { }
    return (int)*rbr;
}

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include "object.h"
#include <assert.h>

void Object_destroy(void *self)
{
    Object *obj = self;

    if(obj) {
        if(obj->description) free(obj->description);
        free(obj);
    }
}

void Object_describe(void *self)
{
    Object *obj = self;
    printf("%s.\n", obj->description);
}

int Object_init(void *self)
{
    // do nothing really
    return 1;
}

void *Object_move(void *self, Direction direction)
{
    printf("You can't go that direction.\n");
    return NULL;
}

int Object_attack(void *self, int damage)
{
    printf("You can't attack that.\n");
    return 0;
}

void *Object_new(size_t size, Object proto, char *description)
{
    // setup the default functions in case they aren't set
    if(!proto.init) proto.init = Object_init;
    if(!proto.describe) proto.describe = Object_describe;
    if(!proto.destroy) proto.destroy = Object_destroy;
    if(!proto.attack) proto.attack = Object_attack;
    if(!proto.move) proto.move = Object_move;

    // this seems weird, but we can make a struct of one size,
    // then point a different pointer at it to "cast" it
    Object *el = calloc(1, size);
    *el = proto;

    // copy the description over
    el->description = strdup(description);

    // initialize it with whatever init we were given
    if(!el->init(el)) {
        // looks like it didn't initialize properly
        el->destroy(el);
        return NULL;
    } else {
        // all done, we made an object of any type
        return el;
    }
}
#include <stdio.h>
#include <errno.h>
#include <stdlib.h>
#include <string.h>
#include "ex19.h"

//打怪
int Monster_attack(void *self, int damage)
{
    Monster *monster = self;

    printf("You attack %s!\n", monster->_(description));

    monster->hit_points -= damage; // monster->hit_points = monster->hit_points - damage;

    if(monster->hit_points > 0) {
        printf("It is still alive.\n");
        return 0;
    } else {
        printf("It is dead!\n");
        return 1;
    }
}
//初始化怪，血条
int Monster_init(void *self)
{
    Monster *monster = self;
    monster->hit_points = 10;
    return 1;
}
//怪结构体的部分声明
Object MonsterProto = {
    .init = Monster_init,
    .attack = Monster_attack
};

//房间内移动，处理进下一个房间的逻辑
void *Room_move(void *self, Direction direction)
{
    Room *room = self;
    Room *next = NULL;//next room

    if(direction == NORTH && room->north) {
        printf("You go north, into:\n");
        next = room->north;
    } else if(direction == SOUTH && room->south) {
        printf("You go south, into:\n");
        next = room->south;
    } else if(direction == EAST && room->east) {
        printf("You go east, into:\n");
        next = room->east;
    } else if(direction == WEST && room->west) {
        printf("You go west, into:\n");
        next = room->west;
    } else {
        printf("You can't go that direction.");
        next = NULL;
    }

    if(next) {
        next->_(describe)(next);//next->proto.describe(next)
    }

    return next;
}

//房间内战斗逻辑。如果里面有怪就可以打
int Room_attack(void *self, int damage)
{
    Room *room = self;
    Monster *monster = room->bad_guy;

    if(monster) {
        monster->_(attack)(monster, damage);//monster->proto.attack(monster,damage)
        return 1;
    } else {
        printf("You flail in the air at nothing. Idiot.\n");
        return 0;
    }
}


Object RoomProto = {
    .move = Room_move,
    .attack = Room_attack
};


void *Map_move(void *self, Direction direction)
{
    Map *map = self;
    Room *location = map->location; //maplocation是当前房间号
    Room *next = NULL;

    next = location->_(move)(location, direction);//next = location->proto.move(location, direction); //调用当前所在房间的移动逻辑

    if(next) {
        map->location = next;
    }

    return next;
}

int Map_attack(void *self, int damage)
{
    Map* map = self;
    Room *location = map->location;

    return location->_(attack)(location, damage);
}



int process_input(Map *game)
{
    printf("\n> ");

    char ch = vsa_getchar();
    vsa_getchar(); // eat ENTER

    int damage = rand() % 100;

    switch(ch) {
        case 'q':
            printf("Bye.\n");
            return 0;
        case -1:
            printf("Giving up? You suck.\n");
            return 0;
            break;

        case 'w':
            game->_(move)(game, NORTH);
            break;

        case 's':
            game->_(move)(game, SOUTH);
            break;

        case 'd':
            game->_(move)(game, EAST);
            break;

        case 'a':
            game->_(move)(game, WEST);
            break;

        case 'j':

            game->_(attack)(game, damage);
            break;
        case 'l':
            printf("You can go:\n");
            if(game->location->north) printf("NORTH\n");
            if(game->location->south) printf("SOUTH\n");
            if(game->location->east) printf("EAST\n");
            if(game->location->west) printf("WEST\n");
            break;

        default:
            printf("What?: %d\n", ch);
    }

    return 1;
}


#include <stdio.h>
#include <errno.h>
#include <stdlib.h>
#include <string.h>
#include "ex19.h"



int Map_init(void *self)
{
    Map *map = self;

    // make some rooms for a small map
    Room *gym = NEW(Room, "The gym where u need to fight against Van");
    Room *dungeon = NEW(Room, "The dungeon where u need to defeat VAN--the ANGEL of DEEP DARK FANTASY");
    Room *hospital = NEW(Room, "defeat the evil doctor");
    Room *mansion = NEW(Room, "Mansion of Senpai The Beast");
    Room *membership_based_restaurant = NEW(Room, "membership_based_restaurant,where u need to finish the cuisine");

    // put the bad guy in the arena
    gym->bad_guy = NEW(Monster, "VAN");
    dungeon->bad_guy = NEW(Monster, "VANN");
    hospital->bad_guy = NEW(Monster, "Chunping");
    mansion->bad_guy = NEW(Monster, "Senpai the beast");
    membership_based_restaurant->bad_guy = NEW(Monster, "The cuisine");

    // setup the map rooms
    gym->north = dungeon;

    dungeon->north = hospital;
    dungeon->south = gym;
    hospital->north = mansion;
    hospital->south = dungeon;
    mansion->north = membership_based_restaurant;
    mansion->south = hospital;
    membership_based_restaurant->south = mansion;
    
    // start the map and the character off in the hall
    map->start = gym;
    map->location = gym;

    return 1;
}

Object MapProto = {
    .init = Map_init,
    .move = Map_move,
    .attack = Map_attack
};



int main(int argc, char *argv[])
{
    // simple way to setup the randomness
    /* VSA32 runtime has no time(); use fixed seed for reproducible demo. */
    srand(1);

    // make our map to work with
    Map *game = NEW(Map, "The Hell");

    printf("You enter the ");
    game->location->_(describe)(game->location);

    while(process_input(game)) {
    }

    return 0;
}