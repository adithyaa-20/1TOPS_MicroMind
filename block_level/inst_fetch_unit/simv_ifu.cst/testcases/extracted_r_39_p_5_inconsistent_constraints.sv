class c_39_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_39_5;
    c_39_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1111x01xxz1x1010zz1x0x1100101010zzxxzzxxxzxzxzxzzzxxxxxxxzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
