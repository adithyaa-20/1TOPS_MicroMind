class c_46_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_46_6;
    c_46_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001x00xxzx0x1z0011xx1xz00xz11000xzzzxzxzzxxzzzxzzxxzzxzxzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
