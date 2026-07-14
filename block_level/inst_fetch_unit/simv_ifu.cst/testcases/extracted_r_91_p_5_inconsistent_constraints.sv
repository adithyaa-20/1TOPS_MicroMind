class c_91_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_91_5;
    c_91_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zzzz0001111xz1x1z0x0zzz010xzz1xxzzzxxxzxxxzzxxxzxxxzxzzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
