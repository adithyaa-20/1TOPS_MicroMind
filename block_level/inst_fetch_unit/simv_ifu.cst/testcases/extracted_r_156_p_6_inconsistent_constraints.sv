class c_156_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_156_6;
    c_156_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x001x0zx1111x1x11x1011x0x11x0111zzxzxzxzzzxzzxxxzzxxxxzzzxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
