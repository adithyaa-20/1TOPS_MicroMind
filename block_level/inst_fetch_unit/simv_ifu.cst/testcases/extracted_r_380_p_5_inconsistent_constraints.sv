class c_380_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_380_5;
    c_380_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx10zzzz1x0xzz1xz0zz11101x0x11z1xxzxzzxzzxzzzzxzxzxzxxzzzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
