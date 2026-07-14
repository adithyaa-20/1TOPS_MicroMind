class c_117_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_117_5;
    c_117_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z111zz1zxx1xxxxz1x0z0xx0xz010xxxxxxxzzxxzxzxzxxzxzzxxxzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
