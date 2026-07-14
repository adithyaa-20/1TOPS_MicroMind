class c_140_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_140_5;
    c_140_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1000x0x11x0xzx1z0xz0z1z0z00zxzzxxzzzzxxzxzxxzzzxxxxxzzxzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
