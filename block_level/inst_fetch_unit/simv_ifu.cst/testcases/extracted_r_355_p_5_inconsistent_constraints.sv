class c_355_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_355_5;
    c_355_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xx1zzzzz1x00zzx11z0z1xz00x100zzxzxzzzxzxxzzzxzzxzxxzxxzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
