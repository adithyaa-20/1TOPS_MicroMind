class c_14_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_14_5;
    c_14_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xz001zzx011xx10xx1011zz1z1100xxxzzxxzxzzzxzxxzxxzzzzxzzxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
