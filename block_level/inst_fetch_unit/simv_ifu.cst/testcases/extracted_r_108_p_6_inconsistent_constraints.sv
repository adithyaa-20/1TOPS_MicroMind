class c_108_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_108_6;
    c_108_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1011z1xx1zzxz0zzxxz10110zx10z1xxxzxxzxzxzzxxxzxxzzzzxxxxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
