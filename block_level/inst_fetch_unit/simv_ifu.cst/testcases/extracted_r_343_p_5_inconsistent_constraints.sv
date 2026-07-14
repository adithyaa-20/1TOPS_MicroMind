class c_343_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_343_5;
    c_343_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xxz11010x100z1z0x0z0xxzxxx110zzzzzzxxxzzzzzxxxxxxzxzxzzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
