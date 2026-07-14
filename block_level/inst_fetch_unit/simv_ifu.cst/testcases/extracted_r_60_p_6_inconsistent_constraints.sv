class c_60_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_60_6;
    c_60_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0zxzx1z1zx00z1z11z10zzzxzxz010xxzzzzzzzzxxxxzxzzzzxzzxxzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
