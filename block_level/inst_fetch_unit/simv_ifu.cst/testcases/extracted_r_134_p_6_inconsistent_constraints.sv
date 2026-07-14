class c_134_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_134_6;
    c_134_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xzz0xx1xxxxzxxz10zxz100xzzzzx0xxxzxxzxxxzzxxxzzxzxzxxzzzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
