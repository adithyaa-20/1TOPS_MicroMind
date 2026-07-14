class c_120_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_120_5;
    c_120_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx010x1zx01zz1x1zxzxxxz1x01zx00xxzxxxxxzxzxzxzxzzzxxxzxxzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
