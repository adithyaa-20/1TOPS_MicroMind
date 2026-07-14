class c_100_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_100_6;
    c_100_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001z1xzx0z0xx1x1zxx0z00100000010xzxzxzxzxzzxxxxxxzxzzzzzzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
