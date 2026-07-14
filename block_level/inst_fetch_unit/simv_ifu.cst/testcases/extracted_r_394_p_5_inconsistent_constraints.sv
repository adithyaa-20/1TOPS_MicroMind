class c_394_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_394_5;
    c_394_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00x1zx00xx0001z0xxx0xzzxz001z0zxxxxxzzzzxzzzxzzxzxzzxzxzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
