class c_357_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_357_5;
    c_357_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1z01110xz0x0xx0zzzzx1x0010x011xzzxxxxxxzzzzxzxzzzzxxzzzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
