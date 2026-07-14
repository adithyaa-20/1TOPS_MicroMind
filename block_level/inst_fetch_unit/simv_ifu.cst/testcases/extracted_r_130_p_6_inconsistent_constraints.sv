class c_130_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_130_6;
    c_130_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx1zzzz0zzzx0x0x001zz0z0z0x0xz1xxxxxxxxzzzxzxzzzxzxzzxxxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
