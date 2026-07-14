class c_69_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_69_5;
    c_69_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zxz0z10zzxxz1z110z0x1z0100zxz1xxzxxxxxzxxxzzzzxzzzxzxxzzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
