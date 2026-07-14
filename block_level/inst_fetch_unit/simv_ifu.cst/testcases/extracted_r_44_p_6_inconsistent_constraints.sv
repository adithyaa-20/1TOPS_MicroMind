class c_44_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_44_6;
    c_44_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00z0100100z000111zzxx10xz010z1zzzzzxxxxzzzxxzzxzzzzzxxxxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
