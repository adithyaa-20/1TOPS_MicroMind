class c_209_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_209_5;
    c_209_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx00x010x0x0z0x0xz0zz00xz110zz0xzzxxzxxzxxxxxxzzzxzzxxxxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
