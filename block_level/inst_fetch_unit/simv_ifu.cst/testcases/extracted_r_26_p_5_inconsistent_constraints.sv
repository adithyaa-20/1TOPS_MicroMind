class c_26_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_26_5;
    c_26_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xz10101z1z00xzz00zz0000000zzx0zxxxxzzxxxzxxxxxxxzxzxzxxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
