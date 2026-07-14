class c_408_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_408_5;
    c_408_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xz0zxx1x1x1xx0x10z111101z1xzz1zxxxxxzzzzzxxxxzxzzzxxxzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
