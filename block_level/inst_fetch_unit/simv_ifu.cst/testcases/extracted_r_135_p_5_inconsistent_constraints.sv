class c_135_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_135_5;
    c_135_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110z1x11111z00zzz00xz1x1xx0xzxxzxzzxxzzxzzzzxzzxxxxzxzxxxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
