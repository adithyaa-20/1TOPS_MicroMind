class c_20_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_20_6;
    c_20_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1xx110zz1z0xx0zxx1011xzz11x100zxxxzzxzzxxxzxxxzzzzxxxzzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
