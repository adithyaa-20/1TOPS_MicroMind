class c_238_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_238_5;
    c_238_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z00zz001xx0001x10z01zzx1000x001zzxxxzxzxzzxxzzzzxzzzxxxzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
