class c_92_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_92_5;
    c_92_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx10xz111000z0xz10z1z11x0zxz00xzxxxxzzzzxzzxzxzxzzzxzzzzxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
