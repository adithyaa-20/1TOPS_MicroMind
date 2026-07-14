class c_208_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_208_6;
    c_208_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0xz1xzx0z0zx00zzx10x1z01x0z001zxzzxxxzxxxzzxzxxxzxxzzxxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
