class c_451_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_451_5;
    c_451_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00x1010z1xxx1x00z01x1zzz0zxz0x1zxxzzxxxxzzzzzzzzzxxxxxzzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
