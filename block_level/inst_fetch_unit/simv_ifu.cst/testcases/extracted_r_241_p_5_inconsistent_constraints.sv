class c_241_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_241_5;
    c_241_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1x1z1xz0z11zxx0z0x01xxz0x1z101zzzxxxxxzxxzzxzzzzxzzzzzzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
