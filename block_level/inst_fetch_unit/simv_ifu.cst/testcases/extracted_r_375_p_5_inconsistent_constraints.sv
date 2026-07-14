class c_375_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_375_5;
    c_375_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z111xxz0xx0xz0x1zx1z1z1xxzz1zxzxzzxzzxxxxzxzzzzxzzxzxzxzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
