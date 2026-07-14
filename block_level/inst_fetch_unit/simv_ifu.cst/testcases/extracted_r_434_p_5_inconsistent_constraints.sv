class c_434_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_434_5;
    c_434_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x00xz110000xz01zzz0zzz000zx0xxxzxzxxzzxzxxzxzzzxxxzxxzzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
