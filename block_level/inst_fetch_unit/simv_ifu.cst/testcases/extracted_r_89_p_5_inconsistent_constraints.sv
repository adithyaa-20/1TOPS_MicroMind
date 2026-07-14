class c_89_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_89_5;
    c_89_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxz1zzx10z0z11z0zzzz1zzxx1zz01zxxzxxxxxzzzzxzxzxzxxxxzzxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
