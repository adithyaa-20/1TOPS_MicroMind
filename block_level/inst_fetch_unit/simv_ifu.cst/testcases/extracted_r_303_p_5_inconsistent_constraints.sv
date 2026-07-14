class c_303_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_303_5;
    c_303_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010z1xz1z001xzxzzx0zzxxxxz1z0z0xzxxzxzzzzzxxxzxzzzxxxxxzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
