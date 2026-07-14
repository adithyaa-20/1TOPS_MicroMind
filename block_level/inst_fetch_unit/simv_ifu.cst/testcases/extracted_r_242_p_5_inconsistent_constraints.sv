class c_242_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_242_5;
    c_242_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz0xzx10x100xx100z0x11x0zxxxx11xzzzxxzxzxzxxzxxzxxzzxxxzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
