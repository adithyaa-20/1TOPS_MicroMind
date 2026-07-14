class c_344_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_344_5;
    c_344_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1011z110xx1x1zz10x00x1xz01zz0z1xzxxzxzzxzxxzzxxxzxzzxxxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
