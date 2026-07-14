class c_147_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_147_5;
    c_147_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxz1zzzz0zzxzx011xz1zxzzzx000xzxxxzzzzzxxzzxxzzzzzzxxxxzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
