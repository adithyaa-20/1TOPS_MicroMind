class c_4_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_4_6;
    c_4_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0z010z1zz011zxx10xzz110zxx00x0zzzzzxxxzxzxzzzxzzxxzzzxzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
