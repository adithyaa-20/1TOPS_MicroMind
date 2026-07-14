class c_80_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_80_6;
    c_80_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxx0x000xz010xzzz11z1z11zxzx01zxxxzzzzzzzzxxzxzxzzzzzxzzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
