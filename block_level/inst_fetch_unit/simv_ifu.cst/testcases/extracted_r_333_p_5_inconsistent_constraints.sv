class c_333_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_333_5;
    c_333_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001101zzz1z11z0z1xx00zzzz0xz0x1xzxxzzzzzzxzzzxxzxzxxxzzxzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
