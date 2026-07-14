class c_140_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_140_6;
    c_140_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx10zzzz111z1x1z011zx11xx1xx00z0xzzzzzxxzzxxxzzzzxxxxzxxxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
