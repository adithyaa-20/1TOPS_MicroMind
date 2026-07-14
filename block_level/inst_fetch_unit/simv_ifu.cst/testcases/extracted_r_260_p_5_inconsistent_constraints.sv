class c_260_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_260_5;
    c_260_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xz101x1xz0z101x1x011zx00x1zxz0zxzzzzxxzxxzxxxzxxzxzzzzzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
