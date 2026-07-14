class c_313_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_313_5;
    c_313_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x0zxxx101xz001z001x1x0xx01xxz1zzxxzzxxzxxxzxzxxxxxzzxxxxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
