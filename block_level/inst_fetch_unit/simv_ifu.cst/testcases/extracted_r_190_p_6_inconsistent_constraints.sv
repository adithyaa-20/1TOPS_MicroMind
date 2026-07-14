class c_190_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_190_6;
    c_190_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xzzzzzx010xzz1010000x1xxz1x0zxxxzxxzxxxzxzzzzxzzzxxzxzxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
