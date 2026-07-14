class c_176_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_176_6;
    c_176_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1101z01zz10zx1xz1zxx01zzxxz0010zzzzxxxxzzzzzxxzzxxzxzxzzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
