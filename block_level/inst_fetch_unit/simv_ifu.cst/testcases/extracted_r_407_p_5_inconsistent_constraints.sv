class c_407_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_407_5;
    c_407_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zxx100xz0x1zz011xz011xzzx1111zzxxxzxzxxzxxxxzzxzxxzxzxxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
