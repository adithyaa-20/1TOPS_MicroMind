class c_391_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_391_5;
    c_391_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz11zzxzz0x1xx0xz00zzx0zxzxx11zxzxxxzxxxxzzzzxxxxxzzxxxxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
