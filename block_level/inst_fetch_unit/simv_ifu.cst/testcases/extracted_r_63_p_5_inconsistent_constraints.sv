class c_63_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_63_5;
    c_63_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xzx0xz10zzz10zzx1100z1z000x0xxxzzxxzxzzxxzxxxxxzzxzxzzzxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
