class c_220_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_220_6;
    c_220_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xxzzz010100xzzxzz111zxx0zx110zxzxxzzzxxzzzxzxzzxxzzzxxxxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
