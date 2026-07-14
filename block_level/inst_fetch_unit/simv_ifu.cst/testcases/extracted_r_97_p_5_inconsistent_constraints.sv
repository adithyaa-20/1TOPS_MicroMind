class c_97_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_97_5;
    c_97_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xz0zzx1110100x1zz001xxz100z1xzxzzzzzxxzzxxzxxxzzzxxzxzzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
