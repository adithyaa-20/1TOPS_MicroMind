class c_212_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_212_6;
    c_212_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00xz1x01xzz0x1z1xz11xxzz0zxx0x0xzzzzzzxxzzzzzzzxzzzzxxxxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
